// 生成亲属称谓数据 pages/app/relationship/rel-data.uts
//
// 数据来源：https://github.com/mumuy/relationship （MIT）
//   用法：先取该库的构建产物，再生成数据
//     git clone --depth 1 https://github.com/mumuy/relationship /tmp/relationship
//     node scripts/gen-relationship-data.mjs /tmp/relationship/dist/relationship.min.mjs
//
// 口径：
//   · 每层 10 种关系：爸爸 妈妈 老公 老婆 儿子 女儿 哥哥 弟弟 姐姐 妹妹，最多 4 层，全组合逐个问库
//   · 不含「老公」的组合按「我」是男性（sex=1）算，含「老公」的按女性（sex=0）算
//   · 正向称谓可能多个候选，用 / 连接；反向称谓由库的 reverse 模式给出（去掉「自己」）
//   · 结果按 64KB 以内切块写入 REL_DATA_CHUNKS，避免编译到 Android 时字符串常量过长

import fs from 'node:fs'
import path from 'node:path'
import { pathToFileURL } from 'node:url'

const distPath = process.argv[2]
if (!distPath) {
	console.error('用法：node scripts/gen-relationship-data.mjs <relationship.min.mjs 路径>')
	process.exit(1)
}

const { default: relationship } = await import(pathToFileURL(path.resolve(distPath)).href)

const STEPS = [
	['f', '爸爸'], ['m', '妈妈'], ['h', '老公'], ['w', '老婆'], ['s', '儿子'],
	['d', '女儿'], ['o', '哥哥'], ['l', '弟弟'], ['j', '姐姐'], ['e', '妹妹']
]
const CN = Object.fromEntries(STEPS)
const CODES = STEPS.map((s) => s[0])

function* chains(prefix, depth) {
	if (depth === 0) {
		yield prefix
		return
	}
	for (const code of CODES) {
		yield* chains(prefix + code, depth - 1)
	}
}

function uniq(list) {
	const out = []
	for (const item of list) {
		if (item && !out.includes(item)) {
			out.push(item)
		}
	}
	return out
}

const entries = []
for (let depth = 1; depth <= 4; depth++) {
	for (const code of chains('', depth)) {
		const text = code.split('').map((c) => CN[c]).join('的')
		const sex = code.includes('h') ? 0 : 1
		let forward = []
		try {
			forward = relationship({ text, sex }) || []
		} catch (err) {
			forward = []
		}
		if (forward.length === 0) {
			continue
		}
		const names = uniq(forward)
		const reverses = []
		for (const name of names) {
			try {
				const result = relationship({ text: name, reverse: true, sex }) || []
				for (const item of result) {
					if (item && item !== '自己' && !reverses.includes(item)) {
						reverses.push(item)
					}
				}
			} catch (err) {
				// 个别称谓查不到反向就留空
			}
		}
		entries.push(code + '|' + names.join('/') + '|' + reverses.join('/'))
	}
}

// 按 <= 6000 字节切块
const chunks = []
let current = []
let currentBytes = 0
for (const entry of entries) {
	const bytes = Buffer.byteLength(entry, 'utf8') + 1
	if (currentBytes + bytes > 6000) {
		chunks.push(current.join(';'))
		current = []
		currentBytes = 0
	}
	current.push(entry)
	currentBytes += bytes
}
if (current.length > 0) {
	chunks.push(current.join(';'))
}

const lines = [
	'// 亲属称谓数据（由 scripts/gen-relationship-data.mjs 从 mumuy/relationship 生成，勿手工编辑）',
	'//',
	'// 数据格式：每条 `关系链编码|正向称谓|反向称谓`，多条用 ; 连接。',
	'// 关系链编码每个字符是一步关系：f 爸爸 / m 妈妈 / h 老公 / w 老婆 / s 儿子 / d 女儿 /',
	'// o 哥哥 / l 弟弟 / j 姐姐 / e 妹妹。例如 fm 是「爸爸的妈妈」= 奶奶，fmo 是「爸爸的妈妈的哥哥」。',
	'// 正向称谓可能是多个候选（长幼未知时），用 / 分隔；反向称谓是对方如何称呼「我」。',
	'// 生成口径：不含「老公」的关系链按「我」是男性计算，含「老公」的按女性计算，最高 4 层关系。',
	'',
	`export const REL_STEP_CODES: string[] = [${CODES.map((c) => `'${c}'`).join(', ')}]`,
	'',
	`export const REL_STEP_NAMES: string[] = [${STEPS.map((s) => `'${s[1]}'`).join(', ')}]`,
	'',
	'// 数据分块存放：单个字符串常量不能超过 64KB，切成小块再拼起来',
	'export const REL_DATA_CHUNKS: string[] = [',
	...chunks.map((chunk) => `\t'${chunk}',`),
	']',
	''
]

const target = path.resolve(import.meta.dirname, '../pages/app/relationship/rel-data.uts')
fs.writeFileSync(target, lines.join('\n'))
console.log(`已写入 ${target}：${entries.length} 条，${chunks.length} 块`)
