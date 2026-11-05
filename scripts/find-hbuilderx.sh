#!/usr/bin/env bash
# 定位 HBuilderX CLI，输出可在当前 shell 中直接执行的 POSIX 路径。
# 查找顺序：HBUILDERX_CLI > HBUILDERX_HOME > 常见安装目录（取版本号最新者）。
set -u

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

candidates=()
add() {
	[ -n "$1" ] && [ -f "$1" ] && candidates+=("$1")
	return 0
}

# 1. 显式指定
if [ -n "${HBUILDERX_CLI:-}" ]; then
	add "$(to_posix "$HBUILDERX_CLI")"
fi
if [ -n "${HBUILDERX_HOME:-}" ]; then
	add "$(to_posix "$HBUILDERX_HOME")/cli.exe"
	add "$(to_posix "$HBUILDERX_HOME")/cli"
fi

shopt -s nullglob

# 2. Windows / WSL 常见安装位置（/mnt/d 与 Git Bash 的 /d 都覆盖）
# Git Bash 的盘符挂载点不会出现在根目录 glob 中，因此显式枚举。
roots=(
	/mnt/{a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z}
	/{a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z}
)
for root in "${roots[@]}"; do
	[ -d "$root" ] || continue
	for p in \
		"$root"/ide/HBuilderX*/HBuilderX/cli.exe \
		"$root"/HBuilderX*/HBuilderX/cli.exe \
		"$root"/HBuilderX/cli.exe \
		"$root"/"Program Files"/HBuilderX/cli.exe \
		"$root"/"Program Files (x86)"/HBuilderX/cli.exe \
		"$root"/env/HBuilderX*/HBuilderX/cli.exe \
		"$root"/env/HBuilderX*/cli.exe; do
		add "$p"
	done
done

# 3. macOS / Linux
for p in \
	/Applications/HBuilderX.app/Contents/MacOS/cli \
	/Applications/HBuilderX-Alpha.app/Contents/MacOS/cli \
	/opt/HBuilderX/cli \
	"$HOME"/HBuilderX/cli; do
	add "$p"
done

if [ ${#candidates[@]} -eq 0 ]; then
	# 找不到时允许回退到 PATH 中的 cli
	command -v cli.exe 2>/dev/null || command -v cli 2>/dev/null || true
	exit 0
fi

printf '%s\n' "${candidates[@]}" | sort -uV | tail -n 1
