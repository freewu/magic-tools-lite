#!/usr/bin/env bash
# 生成 just 命令一览（中文分组排版）。
# 由 justfile 的 default（直接执行 just）调用，数据来源为 `just --list --unsorted`，
# 因此新增命令时只需在 justfile 里写好注释与 [group('...')]，帮助内容不会过期。
#
# 用法：scripts/just-help.sh [just 可执行文件路径]

set -uo pipefail

# 传入的 just 路径可能因 Windows / WSL / Git Bash 路径形式不同而无法直接执行，
# 这里统一做一次转换，并在失败时回退到 PATH 中的 just。
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JUST_BIN="${1:-just}"

if ! "$JUST_BIN" --version >/dev/null 2>&1; then
	resolved="$(bash "$script_dir/to-posix.sh" "$JUST_BIN" 2>/dev/null)"
	[ -n "$resolved" ] && JUST_BIN="$resolved"
fi
if ! "$JUST_BIN" --version >/dev/null 2>&1; then
	JUST_BIN="$(command -v just 2>/dev/null || printf '%s' "$JUST_BIN")"
fi
if ! "$JUST_BIN" --version >/dev/null 2>&1; then
	printf '未找到可执行的 just（已尝试：%s）。\n' "${1:-just}" >&2
	printf '请确认 just 已安装并在 PATH 中，或直接运行 just --list 查看命令。\n' >&2
	exit 1
fi

if ! list=$("$JUST_BIN" --list --unsorted 2>/dev/null) || [ -z "$list" ]; then
	exec "$JUST_BIN" --list
fi

declare -a groups=() names=() descs=()

group="其它"
while IFS= read -r line; do
	[ -z "${line//[[:space:]]/}" ] && continue
	case "$line" in
	"Available recipes:"*) continue ;;
	esac

	body="${line#"${line%%[![:space:]]*}"}" # 去掉行首缩进

	# 分组标题行：[环境] / [运行] ...
	if [[ $body =~ ^\[(.+)\]$ ]]; then
		group="${BASH_REMATCH[1]}"
		continue
	fi

	name="$(printf '%s' "$body" | sed 's/[[:space:]]\{1,\}#.*$//; s/[[:space:]]*$//')"
	desc="$(printf '%s' "$body" | sed -n 's/^[^#]*[[:space:]]#[[:space:]]*//p')"
	[ -z "$name" ] && continue

	groups+=("$group")
	names+=("$name")
	descs+=("$desc")
done <<<"$list"

if [ ${#names[@]} -eq 0 ]; then
	exec "$JUST_BIN" --list
fi

# 命令列宽度（按最长的命令签名对齐）
width=20
for name in "${names[@]}"; do
	[ ${#name} -gt $width ] && width=${#name}
done
[ $width -gt 52 ] && width=52

bold="" dim="" reset=""
if [ -t 1 ]; then
	bold=$'\033[1m'
	dim=$'\033[2m'
	reset=$'\033[0m'
fi

printf '\n%s%s · just 命令一览%s\n' "$bold" "magic-tools-lite" "$reset"
printf '%s用法: just <命令> [参数...]   （直接执行 just 即显示本帮助）%s\n' "$dim" "$reset"

prev=""
for i in "${!names[@]}"; do
	if [ "${groups[$i]}" != "$prev" ]; then
		printf '\n%s[%s]%s\n' "$bold" "${groups[$i]}" "$reset"
		prev="${groups[$i]}"
	fi
	if [ -n "${descs[$i]}" ]; then
		printf '  %-*s  %s\n' "$width" "${names[$i]}" "${descs[$i]}"
	else
		printf '  %s\n' "${names[$i]}"
	fi
done

printf '\n%s提示：just doctor 检查 just / HBuilderX / node / git 环境；just check 做项目结构自检。%s\n\n' "$dim" "$reset"
