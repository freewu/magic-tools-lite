#!/usr/bin/env bash
# 把当前 bash 环境中的 POSIX 路径转换为 Windows 原生路径（给 cli.exe 等 Windows 程序用）。
#
# 兼容三种环境：
#   - WSL        : /mnt/d/a/b -> D:\a\b
#   - Git Bash   : /d/a/b     -> D:\a\b
#   - Linux/macOS: 原样输出（这类平台上的 cli 本身接受 POSIX 路径）
#
# 用法：scripts/to-win.sh <path> [path...]
# 已是 Windows 形式的参数（D:\a\b / D:/a/b）与空参数原样输出。

set -u

# 按 /<盘符>/... 的形式还原成 D:\...\...
fallback_win() {
	local rel="$1" drive rest
	drive="$(printf '%s' "${rel:0:1}" | tr 'a-z' 'A-Z')"
	rest="${rel:2}"
	printf '%s:\\%s\n' "$drive" "${rest//\//\\}"
}

is_win_path() {
	case "$1" in
	[A-Za-z]:[\\/]*) return 0 ;;
	esac
	return 1
}

convert_one() {
	local p="${1-}"
	p="${p%$'\r'}" # 去掉可能的 CRLF 尾巴
	[ -n "$p" ] || return 0
	is_win_path "$p" && {
		printf '%s\n' "$p"
		return 0
	}
	case "$p" in
	/*) ;;
	*)
		printf '%s\n' "$p"
		return 0
		;;
	esac

	# WSL 里 wslpath 最准，Git Bash 里 cygpath 最准；顺序按环境决定
	local tools="cygpath wslpath"
	if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
		tools="wslpath cygpath"
	fi

	local tool out
	for tool in $tools; do
		command -v "$tool" >/dev/null 2>&1 || continue
		out="$("$tool" -w "$p" 2>/dev/null)" || continue
		out="${out%$'\r'}"
		is_win_path "$out" && {
			printf '%s\n' "$out"
			return 0
		}
	done

	# 回退：按挂载前缀还原盘符
	case "$p" in
	/mnt/[A-Za-z]/*) fallback_win "${p#/mnt/}" ;;
	/[A-Za-z]/*) fallback_win "${p#/}" ;;
	*) printf '%s\n' "$p" ;;
	esac
}

for arg in "$@"; do
	convert_one "$arg"
done
