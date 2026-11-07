#!/usr/bin/env bash
# 通过 HBuilderX CLI 把 apk / ipa 安装到模拟器或真机。
#
# 用法：scripts/hbx-install.sh <HBuilderX cli 路径> apk|ipa [安装包路径] [deviceId]
#   * 不传安装包路径：自动取 unpackage 下最新的 .apk / .ipa；
#   * 不传 deviceId：设备列表只有一台（模拟器或真机）时自动使用它，多台则列出让你指定。
#
# 示例：
#   scripts/hbx-install.sh "$HBUILDERX_HOME/cli.exe" apk
#   scripts/hbx-install.sh "$HBUILDERX_HOME/cli.exe" apk unpackage/release/apk/app.apk de8da692

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"

to_win() { bash "$script_dir/to-win.sh" "$1"; }

die() {
	echo "错误：$*" >&2
	exit 1
}

cli="${1-}"
kind="${2-}"
file="${3-}"
device_id="${4-}"

[ -n "$cli" ] || die "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI"
case "$kind" in
apk) platform="android" ;;
ipa) platform="ios-iPhone" ;;
*) die "用法：$(basename "$0") <cli> apk|ipa [安装包路径] [deviceId]" ;;
esac

if [ "$kind" = "apk" ]; then
	device_hint="请先启动 Android 模拟器，或用 USB 连接真机并开启 USB 调试"
else
	device_hint="请用 USB 连接 iOS 真机，并在手机上点“信任此电脑”"
fi

# ---------------------------------------------------------------- 定位安装包

newest_in() {
	local dir="$1" ext="$2"
	[ -d "$dir" ] || return 0
	find "$dir" -iname "*.$ext" -type f -exec ls -td {} + 2>/dev/null | head -n 1
}

find_artifact() {
	local ext="$1" cand
	for cand in \
		"$project_dir/unpackage/release/$ext" \
		"$project_dir/unpackage/dist/build/app-android" \
		"$project_dir/unpackage/dist/build/app-ios" \
		"$project_dir/unpackage/dist/release" \
		"$project_dir/unpackage"; do
		found="$(newest_in "$cand" "$ext")"
		[ -n "$found" ] && {
			printf '%s\n' "$found"
			return 0
		}
	done
	return 1
}

if [ -z "$file" ]; then
	file="$(find_artifact "$kind")" || true
	[ -n "$file" ] || die "在 unpackage 下找不到 .$kind 安装包：请先打包（just pack android / just pack ios）或显式传入路径"
	file_abs="$file"
else
	file_abs="$file"
	case "$file_abs" in
	/*) ;;
	*) file_abs="$project_dir/$file_abs" ;;
	esac
fi
[ -f "$file_abs" ] || die "安装包不存在：$file_abs"

# ---------------------------------------------------------------- 选择设备

list_devices() {
	"$cli" devices list --platform "$platform" 2>&1 | tr -d '\r'
}

device_ids() {
	# 设备行形如：21:30:58.351 Xiaomi 25019PNF3C【de8da692】
	local out ids
	out="$(list_devices)"
	ids="$(printf '%s\n' "$out" | grep -oE '【[^】]+】' | tr -d '【】')"
	if [ -z "$ids" ]; then
		ids="$(printf '%s\n' "$out" | grep -oE '\[[^]]+\]' | tr -d '[]')"
	fi
	printf '%s\n' "$ids" | sed '/^[[:space:]]*$/d'
}

device_label=""
if [ -n "$device_id" ]; then
	device_label="$device_id"
else
	devices_out="$(list_devices)"
	ids="$(device_ids)"
	count=0
	[ -n "$ids" ] && count="$(printf '%s\n' "$ids" | wc -l | tr -d ' ')"
	case "$count" in
	0)
		echo "$devices_out" >&2
		die "未检测到 $platform 设备：$device_hint"
		;;
	1)
		device_id="$(printf '%s\n' "$ids" | head -n 1)"
		device_label="$(printf '%s\n' "$devices_out" | sed '/^[[:space:]]*$/d' | head -n 1)"
		;;
	*)
		printf '%s\n' "$devices_out" >&2
		die "检测到 $count 台 $platform 设备：请用 deviceId 指定目标，例如 $(printf '%s\n' "$ids" | head -n 1)"
		;;
	esac
fi

# ---------------------------------------------------------------- 安装

size="$(du -h "$file_abs" 2>/dev/null | cut -f1)"
echo "安装包：$file_abs${size:+（$size）}"
echo "设备  ：${device_label:-$device_id}"

log="$(mktemp 2>/dev/null || printf '%s' "${TMPDIR:-/tmp}/hbx-install.log")"

"$cli" install "$kind" --file "$(to_win "$file_abs")" --deviceId "$device_id" 2>&1 | tee "$log"
code="${PIPESTATUS[0]}"

# CLI 即使 adb 报错也可能返回 0，因此额外检查输出关键词
if [ "$code" -ne 0 ] || grep -qiE 'failure|failed|error|exception|失败' "$log"; then
	die "安装失败（cli install $kind 退出码 $code）：常见原因有包名/签名冲突（先卸载旧版）、ABI 不匹配、安装包不完整"
fi

echo "✅ 已安装到 $platform 设备 $device_id"
if [ "$kind" = "apk" ]; then
	echo "提示：查看运行日志 just logcat app-android $device_id"
fi
