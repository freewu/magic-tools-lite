#!/usr/bin/env bash
# 发行 Web 版到 GitHub Release（发布后由 .github/workflows/pages.yml 自动部署到 GitHub Pages）
#
# 用法：bash scripts/release-web.sh [选项]
#   --pack-only       只把 unpackage/dist/build/web 打成 zip，不创建 Release
#   --notes "文本"    自定义 Release 说明（默认自动生成）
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
		-h | --help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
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

if [[ -z "$NOTES" ]]; then
	NOTES="Web 版 ${version_name}（versionCode ${version_code:-—}）。

- 产物：\`${zip_name}\`，解压后用任意静态服务器打开 \`index.html\` 即可（hash 路由 + 相对路径，放在任意子目录都能运行）
- 在线版：${pages_url}（本 Release 发布后由 GitHub Actions 自动部署）
- 手机 / 电脑浏览器均可直接访问"
fi

gh release create "$tag" "$zip_path#${zip_name}" --title "${tag}（Web）" --notes "$NOTES"
say ""
say "Release 已发布：$(gh release view "$tag" --json url -q .url)"
say "GitHub Actions 正在把 ${zip_name} 部署到 Pages：${pages_url}"
