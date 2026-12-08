#!/usr/bin/env bash
# 发行 Web 版到 GitHub Release（发布后由 .github/workflows/pages.yml 自动部署到 GitHub Pages）
#
# 用法：bash scripts/release-web.sh [选项]
#   --pack-only       只把 unpackage/dist/build/web 打成 zip，不创建 Release
#   --notes "文本"    自定义 Release 说明（默认：.github/release-notes/<tag>.md，没有则按 README 的「功能」小节自动生成）
#   --notes-file 文件  从文件读取 Release 说明
#   -h, --help        查看帮助
#
# 前置：产物由 just publish-web 生成（just release-web 会自动执行）；创建 Release 需要本机 gh 已 gh auth login。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PKG_NAME="magic-tools-lite"
DIST_DIR="unpackage/dist/build/web"
OUT_DIR="unpackage/release"

PACK_ONLY=0
NOTES=""
NOTES_FILE=""

say() { printf '%s\n' "$*"; }
die() { printf '错误：%s\n' "$*" >&2; exit 1; }

# gh 不读 git 的 http.proxy：未设置代理环境变量时沿用 git 的代理（如 Clash），否则直连 github.com 会超时
if [[ -z "${HTTPS_PROXY:-}${https_proxy:-}${HTTP_PROXY:-}${http_proxy:-}" ]]; then
	git_proxy=$(git config --get http.proxy 2>/dev/null || true)
	if [[ -n "${git_proxy:-}" ]]; then
		export HTTPS_PROXY="$git_proxy" HTTP_PROXY="$git_proxy"
		say "提示：沿用 git 的代理 $git_proxy"
	fi
fi

while [[ $# -gt 0 ]]; do
	case "$1" in
		--pack-only) PACK_ONLY=1; shift ;;
		--notes) NOTES="${2:-}"; shift 2 ;;
		--notes-file) NOTES_FILE="${2:-}"; shift 2 ;;
		-h | --help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*) die "未知参数：$1（--help 查看用法）" ;;
	esac
done

# 版本号唯一来源：manifest.json
read_manifest() {
	sed -n "s/^[[:space:]]*\"$1\"[[:space:]]*:[[:space:]]*\"\{0,1\}\([^\",]*\)\"\{0,1\},\{0,1\}[[:space:]]*$/\1/p" manifest.json | head -n 1
}

version_name=$(read_manifest versionName)
version_code=$(read_manifest versionCode)
[[ -n "$version_name" ]] || die "读不到 manifest.json 的 versionName"

tag="v${version_name}"
zip_name="${PKG_NAME}-web-${version_name}.zip"
zip_path="${OUT_DIR}/${zip_name}"

[[ -f "$DIST_DIR/index.html" ]] || die "找不到 $DIST_DIR/index.html，请先执行 just publish-web"
command -v zip >/dev/null 2>&1 || die "缺少 zip 命令（Git Bash / macOS 自带；Ubuntu 需 apt install zip）"

mkdir -p "$OUT_DIR"
rm -f "$zip_path"
# 打包 Web 产物根目录内容（不带外层目录），解压到任意位置都能直接跑
(cd "$DIST_DIR" && zip -rq "$ROOT/$zip_path" . -x '.*' -x '*/.*')

size=$(du -h "$zip_path" | cut -f1 | tr -d '[:space:]')
files=$(unzip -l "$zip_path" | tail -n 1 | awk '{print $2}')
say "已打包：$zip_path（$size，$files 个文件，versionName=$version_name / versionCode=${version_code:-?}）"

if [[ $PACK_ONLY -eq 1 ]]; then
	say "仅打包模式：未创建 Release"
	exit 0
fi

# ---- 发布前校验 ----
command -v gh >/dev/null 2>&1 || die "缺少 gh（GitHub CLI），请安装后执行 gh auth login"
gh auth status >/dev/null 2>&1 || die "gh 未登录：请先执行 gh auth login"
git rev-parse --git-dir >/dev/null 2>&1 || die "当前目录不是 git 仓库"

branch=$(git rev-parse --abbrev-ref HEAD)
[[ "$branch" == "main" ]] || say "提示：当前分支为 $branch（约定在 main 上发布）"
[[ -z "$(git status --porcelain)" ]] || say "提示：工作区有未提交改动（Release 只包含 Web 产物，建议先按约定提交并推送）"

git rev-parse "@{u}" >/dev/null 2>&1 || die "分支 $branch 没有上游分支，请先 git push -u origin $branch"
ahead=$(git rev-list --count "@{u}..HEAD")
[[ "$ahead" == "0" ]] || die "有 $ahead 个提交未推送，请先 git push（Release tag 必须指向远程已有的提交）"

if git rev-parse -q --verify "refs/tags/${tag}" >/dev/null; then
	die "本地已存在 tag ${tag}；重新发布请先 git tag -d ${tag} && git push origin :refs/tags/${tag}"
fi

# ---- 打 tag 并创建 Release ----
git tag -a "$tag" -m "${PKG_NAME} ${tag}（Web）"
git push origin "$tag"
say "已创建并推送 tag：$tag"

repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
owner=${repo%%/*}
pages_url="https://${owner}.github.io/${repo##*/}/"

# Release 说明优先级：--notes > --notes-file > .github/release-notes/<tag>.md > 按 README「功能」小节自动生成
if [[ -n "$NOTES_FILE" ]]; then
	[[ -f "$NOTES_FILE" ]] || die "找不到说明文件：$NOTES_FILE"
	NOTES=$(cat "$NOTES_FILE")
elif [[ -z "$NOTES" ]] && [[ -f ".github/release-notes/${tag}.md" ]]; then
	NOTES=$(cat ".github/release-notes/${tag}.md")
	say "Release 说明：.github/release-notes/${tag}.md"
elif [[ -z "$NOTES" ]]; then
	features=$(awk '/^## 功能/{f=1;next} /^## /{f=0} f' README.md | sed '/^$/d')
	NOTES="$(cat <<EOF
uni-app x 跨端「常用工具」合集，全部本地计算：不联网、不登录、无广告。

- 在线版：${pages_url}
- Web 离线包：\`${zip_name}\`（解压后用任意静态服务器打开 index.html 即可，hash 路由 + 相对路径，放子目录也能跑）
- 平台：Web / Android / iOS / HarmonyOS

## 功能一览

${features}

## 技术说明

- uni-app x 架构（.uvue / .uts，Vue3 组合式 API，原生渲染），不依赖 uview-ui / uni_modules
- 计算与数据全部内置，无网络请求、无广告 SDK；设置项与输入记忆存本地
EOF
)"
	say "Release 说明：按 README「功能」小节自动生成"
fi

gh release create "$tag" "$zip_path#${zip_name}" --title "${tag}（Web）" --notes "$NOTES"
say ""
say "Release 已发布：$(gh release view "$tag" --json url -q .url)"
say "GitHub Actions 正在把 ${zip_name} 部署到 Pages：${pages_url}"
