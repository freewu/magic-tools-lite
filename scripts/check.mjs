#!/usr/bin/env node
// 项目结构自检：确保 uni-app x 约定与资源引用一致。
// 用法：node scripts/check.mjs（或 just check）
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const errors = []
const warnings = []

const rel = (p) => p.slice(ROOT.length + 1)
const error = (msg) => errors.push(msg)
const warn = (msg) => warnings.push(msg)

function readJson(file) {
	try {
		return JSON.parse(readFileSync(file, 'utf8'))
	} catch (e) {
		error(`${file} 解析失败：${e.message}`)
		return null
	}
}

function walk(dir, out = []) {
	if (!existsSync(dir)) return out
	for (const entry of readdirSync(dir, { withFileTypes: true })) {
		const p = join(dir, entry.name)
		if (entry.isDirectory()) walk(p, out)
		else out.push(p)
	}
	return out
}

// 1. manifest.json：必须存在 uni-app-x 节点
const manifest = readJson(join(ROOT, 'manifest.json'))
if (manifest) {
	if (typeof manifest['uni-app-x'] !== 'object' || manifest['uni-app-x'] === null) {
		error('manifest.json 缺少 "uni-app-x" 节点，HBuilderX 会将其识别为 uni-app（非 x）项目')
	}
	if (!manifest.appid) {
		warn('manifest.json 的 appid 为空：云打包前需在 HBuilderX 的 manifest.json → 基础配置 里点「重新获取」（需登录 DCloud 账号）')
	}
	// 版本号约定：versionCode = 主×100 + 次×10 + 修订（1.0.0 → 100，1.2.3 → 123）
	const versionName = manifest.versionName
	const versionCode = manifest.versionCode
	if (typeof versionName !== 'string' || !/^\d+\.\d+\.\d+$/.test(versionName)) {
		error(`manifest.json 的 versionName 应为「主.次.修订」三段的数字，当前：${JSON.stringify(versionName)}`)
	} else if (versionCode === undefined || versionCode === null || versionCode === '') {
		error('manifest.json 的 versionCode 缺失')
	} else {
		const [major, minor, patch] = versionName.split('.').map(Number)
		const expect = major * 100 + minor * 10 + patch
		if (String(versionCode) !== String(expect)) {
			warn(`versionCode（${versionCode}）与 versionName（${versionName}）不匹配：按约定应为 ${expect}（主×100 + 次×10 + 修订）`)
		}
	}
	// Web 产物用相对路径（./），才能部署到 GitHub Pages 的子路径
	const webBase = manifest.web?.router?.base
	if (webBase !== './') {
		warn(`manifest.json 的 web.router.base 为 ${JSON.stringify(webBase)}：Web 版按约定应为 "./"（相对路径），否则部署到 GitHub Pages 子路径会 404`)
	}
}

// 2. pages.json：路由与页面文件、tabBar 图标
const pagesJson = readJson(join(ROOT, 'pages.json'))
const pageRoutes = new Set()
if (pagesJson) {
	const pages = Array.isArray(pagesJson.pages) ? pagesJson.pages : []
	if (pages.length === 0) error('pages.json 未配置任何页面')
	for (const page of pages) {
		if (!page || typeof page.path !== 'string') {
			error(`pages.json 存在无效页面配置：${JSON.stringify(page)}`)
			continue
		}
		if (pageRoutes.has(page.path)) warn(`pages.json 页面重复：${page.path}`)
		pageRoutes.add(page.path)
		const file = join(ROOT, `${page.path}.uvue`)
		if (!existsSync(file)) error(`pages.json 中的页面不存在：${page.path}.uvue`)
	}

	const tabBar = pagesJson.tabBar
	if (tabBar && Array.isArray(tabBar.list)) {
		for (const item of tabBar.list) {
			if (!pageRoutes.has(item.pagePath)) {
				error(`tabBar 页面未在 pages 中注册：${item.pagePath}`)
			}
			for (const key of ['iconPath', 'selectedIconPath']) {
				const icon = item[key]
				if (icon && !existsSync(join(ROOT, icon))) error(`tabBar 图标不存在：${icon}`)
			}
		}
	}
}

// 3. 应用商店列表与页面文件保持一致
const appIndex = join(ROOT, 'pages', 'app', 'index.uts')
if (existsSync(appIndex)) {
	const src = readFileSync(appIndex, 'utf8')
	for (const match of src.matchAll(/path:\s*'([^']+)'/g)) {
		const appPath = match[1]
		const file = join(ROOT, 'pages', 'app', `${appPath}.uvue`)
		if (!existsSync(file)) error(`应用列表中的页面不存在：pages/app/${appPath}.uvue`)
		if (!pageRoutes.has(`pages/app/${appPath}`)) {
			error(`应用列表中的页面未在 pages.json 注册：pages/app/${appPath}`)
		}
	}
} else {
	warn('未找到 pages/app/index.uts，跳过应用列表校验')
}

// 4. 每个页面以 scroll-view 作为根节点，且顶层 <text> 显式设置颜色
const sourceFiles = [
	...walk(join(ROOT, 'pages')).filter((f) => f.endsWith('.uvue') || f.endsWith('.uts')),
	...walk(join(ROOT, 'components')).filter((f) => f.endsWith('.uvue') || f.endsWith('.uts')),
]

function analyzeTemplate(file) {
	const src = readFileSync(file, 'utf8')
	const templateMatch = src.match(/<template>([\s\S]*)<\/template>/)
	const styleMatch = src.match(/<style[^>]*>([\s\S]*)<\/style>/)
	const template = templateMatch ? templateMatch[1] : ''
	let style = styleMatch ? styleMatch[1] : ''
	style = style.replace(/\/\*[\s\S]*?\*\//g, '')

	const coloredClasses = new Set()
	for (const rule of style.matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
		if (!/(^|[;\s])color\s*:/.test(rule[2])) continue
		for (const selector of rule[1].matchAll(/\.([\w-]+)/g)) {
			coloredClasses.add(selector[1])
		}
	}

	let depth = 0
	for (const match of template.matchAll(/<(\/?)text\b([^>]*)>/g)) {
		if (match[1] === '/') {
			depth = Math.max(0, depth - 1)
			continue
		}
		const attrs = match[2]
		const cls = (attrs.match(/\bclass="([^"]*)"/) || [])[1] || ''
		const inlineColor = /\bstyle="[^"]*color\s*:/.test(attrs) || /:style=/.test(attrs)
		const classColor = inlineColor || cls.split(/\s+/).some((c) => coloredClasses.has(c))
		if (depth === 0 && !classColor) {
			error(`${rel(file)}：<text class="${cls}"> 未显式设置 color（项目约定）`)
		}
		depth++
	}

	return template
}

for (const file of sourceFiles) {
	if (!file.endsWith('.uvue')) continue
	const template = analyzeTemplate(file)
	// 组件没有整页滚动的要求，只校验页面
	if (rel(file).startsWith('components')) continue
	// 跳过模板开头的注释（注释不是根节点）
	const root = template.trim().replace(/^(<!--[\s\S]*?-->\s*)+/, '').split('\n')[0].trim()
	// 页面根节点：scroll-view 本身，或包裹 flex 布局的外壳 view（内部仍是 scroll-view）
	if (!root.startsWith('<scroll-view') && !(root.startsWith('<view') && /<scroll-view\b/.test(template))) {
		warn(`${rel(file)}：页面模板缺少 <scroll-view> 根节点（项目约定整页滚动）`)
	}
}

// 5. 本地 import 路径必须能解析到真实文件
for (const file of sourceFiles) {
	const src = readFileSync(file, 'utf8')
	for (const match of src.matchAll(/from\s+['"](\.{1,2}\/[^'"]+)['"]/g)) {
		const spec = match[1]
		const base = resolve(dirname(file), spec)
		const candidates = [base, `${base}.uts`, `${base}.uvue`, join(base, 'index.uts')]
		if (!candidates.some((p) => existsSync(p) && statSync(p).isFile())) {
			error(`${rel(file)}：import 路径无法解析 → ${spec}`)
		}
	}
}

// 6. 模板 / 脚本中引用的 /static 资源必须存在
for (const file of sourceFiles) {
	const src = readFileSync(file, 'utf8')
	for (const match of src.matchAll(/['"](\/static\/[^'"]+)['"]/g)) {
		if (!existsSync(join(ROOT, match[1]))) error(`${rel(file)}：静态资源不存在 → ${match[1]}`)
	}
}

// 输出结果
if (warnings.length > 0) {
	console.log(`⚠️  警告 ${warnings.length} 项`)
	for (const w of warnings) console.log(`   - ${w}`)
}
if (errors.length > 0) {
	console.log(`❌ 错误 ${errors.length} 项`)
	for (const e of errors) console.log(`   - ${e}`)
	console.log('\n项目检查未通过')
	process.exit(1)
}
console.log(`✅ 项目检查通过（${pageRoutes.size} 个页面，${sourceFiles.length} 个源文件）`)
