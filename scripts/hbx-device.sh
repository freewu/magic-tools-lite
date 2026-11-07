#!/usr/bin/env bash
# 解析 HBuilderX CLI 的目标设备 ID（模拟器 / 真机通用）。
#
# 用法：scripts/hbx-device.sh <HBuilderX cli 路径> <android|ios-iPhone|ios-simulator|app-harmony> [deviceId]
#   * 传入 deviceId：直接使用；
#   * 不传：设备列表只有一台时自动使用；多台 / 零台时报错并给出操作指引。
# 成功时只把设备 ID 打到 stdout，人读信息走 stderr。

set -u

die() {
	echo "错误：$*" >&2
	exit 1
}

cli="${1-}"
platform="${2-}"
device_id="${3-}"

[ -n "$cli" ] || die "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI"
[ -n "$platform" ] || die "用法：$(basename "$0") <cli> <platform> [deviceId]"

case "$platform" in
android) device_hint="请先启动 Android 模拟器，或用 USB 连接真机并开启 USB 调试" ;;
ios-iPhone) device_hint="请用 USB 连接 iOS 真机，并在手机上点“信任此电脑”" ;;
ios-simulator) device_hint="请先在 Xcode 中启动 iOS 模拟器" ;;
app-harmony) device_hint="请用 USB 连接 HarmonyOS 真机并开启调试，或启动 HarmonyOS 模拟器" ;;
*) device_hint="请先连接设备" ;;
esac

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

if [ -n "$device_id" ]; then
	printf '%s\n' "$device_id"
	exit 0
fi

devices_out="$(list_devices)"
ids="$(device_ids)"
count=0
[ -n "$ids" ] && count="$(printf '%s\n' "$ids" | wc -l | tr -d ' ')"

case "$count" in
0)
	printf '%s\n' "$devices_out" >&2
	die "未检测到 $platform 设备：$device_hint"
	;;
1)
	printf '%s\n' "$devices_out" | sed '/^[[:space:]]*$/d' >&2
	printf '%s\n' "$ids" | head -n 1
	;;
*)
	printf '%s\n' "$devices_out" >&2
	die "检测到 $count 台 $platform 设备：请指定 deviceId（例如 $(printf '%s\n' "$ids" | head -n 1)）"
	;;
esac
