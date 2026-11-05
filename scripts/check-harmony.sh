#!/usr/bin/env bash
# 检查 HBuilderX 的 HarmonyOS 工具链（DevEco Studio）配置是否可用。
#
# HBuilderX 通过 user/settings.json 的 harmony.devTools.path 定位 DevEco Studio 安装目录，
# 期望目录结构（Windows）：bin/devecostudio64.exe、tools/node/node.exe、tools/hvigor/bin/hvigorw.js
# tools/ohpm/bin/pm-cli.js、jbr/bin/java.exe、sdk/<ver>/openharmony/toolchains/{hdc.exe,lib/hap-sign-tool.jar}
#
# 用法：scripts/check-harmony.sh [--require]
#   默认：打印状态，始终退出 0
#   --require：配置不可用时退出 1（供 just run-harmony / pack-harmony 提前拦截）

set -u

require=0
[ "${1:-}" = "--require" ] && require=1

fail() {
	[ "$require" -eq 1 ] && return 1
	return 0
}

to_posix() {
	local p="$1"
	[ -n "$p" ] || return 0
	if [[ "$p" == *\\* || "$p" =~ ^[A-Za-z]: ]]; then
		if command -v wslpath >/dev/null 2>&1; then
			wslpath -u "$p"
			return 0
		fi
		if command -v cygpath >/dev/null 2>&1; then
			cygpath -u "$p"
			return 0
		fi
	fi
	printf '%s\n' "$p"
}

# HBuilderX 用户配置目录（Windows: %APPDATA%\HBuilder X；macOS: ~/Library/Application Support/HBuilder X）
cfg_root=""
if [ -n "${APPDATA:-}" ]; then
	cfg_root="$(to_posix "$APPDATA")/HBuilder X"
elif command -v cmd.exe >/dev/null 2>&1; then
	appdata="$(cmd.exe /c "echo %APPDATA%" 2>/dev/null | tr -d '\r')"
	[ -n "$appdata" ] && cfg_root="$(to_posix "$appdata")/HBuilder X"
else
	cfg_root="$HOME/Library/Application Support/HBuilder X"
fi
settings="$cfg_root/user/settings.json"

devtools=""
[ -f "$settings" ] && devtools="$(sed -n 's/.*"harmony\.devTools\.path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$settings" | head -n 1)"

if [ -z "$devtools" ]; then
	echo "HarmonyOS  : 未配置 harmony.devTools.path（HBuilderX → 工具 → 设置 → 运行配置 → HarmonyOS 开发工具路径，指向 DevEco Studio 安装目录）"
	fail
	exit $?
fi

root="$(to_posix "$devtools")"
# 允许直接填到 devecostudio64.exe
case "${root,,}" in
*/bin/devecostudio64.exe) root="${root%/bin/devecostudio64.exe}" ;;
esac

missing=()
need=(
	bin/devecostudio64.exe
	tools/node/node.exe
	tools/hvigor/bin/hvigorw.js
	tools/ohpm/bin/pm-cli.js
	jbr/bin/java.exe
)
for rel in "${need[@]}"; do
	[ -e "$root/$rel" ] || missing+=("$rel")
done
[ -d "$root/sdk" ] || missing+=("sdk/")

shopt -s nullglob
hdcs=("$root"/sdk/*/openharmony/toolchains/hdc.exe)
signs=("$root"/sdk/*/openharmony/toolchains/lib/hap-sign-tool.jar)
shopt -u nullglob
[ ${#hdcs[@]} -gt 0 ] || missing+=("sdk/<ver>/openharmony/toolchains/hdc.exe")
[ ${#signs[@]} -gt 0 ] || missing+=("sdk/<ver>/openharmony/toolchains/lib/hap-sign-tool.jar")

if [ ${#missing[@]} -eq 0 ]; then
	version=""
	[ -f "$root/product-info.json" ] && version="$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$root/product-info.json" | head -n 1)"
	[ -n "$version" ] && version=" (DevEco Studio $version)"
	echo "HarmonyOS  : $devtools$version ✅"
	exit 0
fi

echo "HarmonyOS  : $devtools 不是有效的 DevEco Studio 安装目录，缺少："
for rel in "${missing[@]}"; do
	echo "             - $rel"
done
echo "             harmony.devTools.path 需指向 DevEco Studio 安装目录（含 bin/devecostudio64.exe、tools/、sdk/、jbr/），"
echo "             而不是 HarmonyOS Command Line Tools（只有 bin/hvigorw.bat、sdk/、tool/）。"
fail
exit $?
