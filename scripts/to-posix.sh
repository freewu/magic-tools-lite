#!/usr/bin/env bash
# 把 Windows 原生路径（D:\a\b / D:/a/b）转换为当前 bash 环境可直接使用的 POSIX 路径。
#
# 兼容三种环境：
#   - WSL        : D:\a\b -> /mnt/d/a/b
#   - Git Bash   : D:\a\b -> /d/a/b
#   - Linux/macOS: 原样输出
#
# 用法：scripts/to-posix.sh <path> [path...]
# 空参数与已是 POSIX 形式的参数原样输出，便于在 justfile / 脚本中直接使用。

set -u

# 按盘符拼出两种可能的挂载形式（WSL 在前，Git Bash 在后）
joined_candidates() {
	local p="$1"
	local drive rest
	drive="$(printf '%s' "${p:0:1}" | tr 'A-Z' 'a-z')"
	rest="${p:2}"
	rest="${rest//\\//}"
	rest="${rest#/}"
	printf '/mnt/%s/%s\n' "$drive" "$rest"
	printf '/%s/%s\n' "$drive" "$rest"
}

convert_one() {
	local p="${1-}"
	p="${p%$'\r'}" # 去掉可能的 CRLF 尾巴
	[ -n "$p" ] || return 0

	case "$p" in
	[A-Za-z]:[\\/]*) ;; # 盘符路径，需要转换
	*)
		printf '%s\n' "$p"
		return 0
		;;
	esac

	# 1. 系统自带工具转换最准；但 Git Bash 的 PATH 里也可能有 wslpath.exe，
	#    因此必须用 -e 校验转换结果是否真实存在。
	local tool out
	for tool in wslpath cygpath; do
		command -v "$tool" >/dev/null 2>&1 || continue
		out="$("$tool" -u "$p" 2>/dev/null)" || continue
		[ -n "$out" ] && [ -e "$out" ] && {
			printf '%s\n' "$out"
			return 0
		}
	done

	# 2. 回退：按盘符拼接，取第一个真实存在的路径
	local cand
	while IFS= read -r cand; do
		[ -e "$cand" ] && {
			printf '%s\n' "$cand"
			return 0
		}
	done < <(joined_candidates "$p")

	# 3. 目标不存在（如待创建的输出路径）：统一给出 WSL 形式
	joined_candidates "$p" 2>/dev/null | head -n 1
}

for arg in "$@"; do
	convert_one "$arg"
done
