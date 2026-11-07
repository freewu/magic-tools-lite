#!/usr/bin/env bash
# 确保 HBuilderX 已启动并就绪（just _ready 的实际实现）。
#
# 背景：HBuilderX CLI 的 `open` 并非可靠的「就绪探针」——
#   * IDE 正在重启 / 启动较慢 / 存在多个实例时，open 可能返回非 0（常见如退出码 5）；
#   * IDE 未运行时，listhost / project list 也不会返回非 0，只打印「请先执行 cli open」提示。
# 因此这里以「能否通过 CLI 连上实例」作为真正的就绪判断，并对 open 失败做有限次重试。
#
# 用法：scripts/hbx-ready.sh <HBuilderX cli 路径>
# 可选环境变量：HBX_READY_ATTEMPTS（默认 3）、HBX_READY_DELAY（默认 2 秒）

set -u

cli="${1-}"
if [ -z "$cli" ]; then
	echo "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI" >&2
	exit 1
fi

attempts="${HBX_READY_ATTEMPTS:-3}"
delay="${HBX_READY_DELAY:-2}"

# 能连上 HBuilderX 实例即视为就绪（IDE 未运行时 CLI 一般不返回非 0，只能靠输出提示判定）
ide_running() {
	out="$("$cli" project list 2>&1)" || return 1
	case "$out" in
		"" | *"cli open"* | *"cli.exe open"*) return 1 ;;
	esac
	return 0
}

# 打印 cli open 自身输出（忽略空行）
show_log() {
	[ -s "$1" ] || return 0
	grep -q '[^[:space:]]' "$1" 2>/dev/null || return 0
	sed -e 's/^/  /' "$1"
}

tmp_log() {
	mktemp 2>/dev/null || printf '%s' "${TMPDIR:-/tmp}/hbx-open.log"
}

if ide_running; then
	exit 0
fi

i=1
while [ "$i" -le "$attempts" ]; do
	log="$(tmp_log)"
	"$cli" open >"$log" 2>&1
	code=$?
	# open 是异步启动，给 IDE 一点时间起来
	sleep "$delay"

	if ide_running; then
		[ "$code" -ne 0 ] && echo "提示：cli open 返回退出码 $code，但 HBuilderX 已就绪，继续执行。"
		show_log "$log"
		rm -f "$log" 2>/dev/null
		exit 0
	fi

	show_log "$log"
	rm -f "$log" 2>/dev/null
	echo "HBuilderX 尚未就绪（第 $i/$attempts 次 cli open，退出码 $code）…" >&2
	i=$((i + 1))
done

cat >&2 <<'EOF'

启动 HBuilderX 失败。请手动打开 HBuilderX 后重试，或排查：
  1. 是否有多个 HBuilderX 实例在运行（cli listhost 可查看）；
  2. HBuilderX 是否以管理员权限运行（普通权限的 CLI 连不上）；
  3. HBUILDERX_HOME / HBUILDERX_CLI 指向的 cli 与运行中的 IDE 是否一致。
EOF
exit 1
