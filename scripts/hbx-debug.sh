#!/usr/bin/env bash
# 打包 + 安装到本机连着的设备（模拟器 / 真机）并进入调试。
#
# 走 HBuilderX CLI 的 launch：编译资源 → 同步到设备上的标准基座 → 以调试模式启动 App，
# 编译与安装日志实时输出（运行期 console 日志可用 just logcat 查看）。
#
# 用法：scripts/hbx-debug.sh <cli> <launch 平台> <项目 Windows 路径> [deviceId] [额外 launch 参数...]
#   launch 平台：app-android | app-harmony | app-ios
#   不传 deviceId：只连了一台设备时自动使用；多台则报错并列出可选 ID。
#
# 示例：
#   scripts/hbx-debug.sh "$HBUILDERX_HOME/cli.exe" app-android 'E:\prj\magic-tools-lite' de8da692

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() {
	echo "错误：$*" >&2
	exit 1
}

cli="${1-}"
launch_platform="${2-}"
project_win="${3-}"
shift 3 2>/dev/null || true

case "$launch_platform" in
app-android) device_platform="android" ;;
app-harmony) device_platform="app-harmony" ;;
app-ios) device_platform="ios-iPhone" ;;
*) die "用法：$(basename "$0") <cli> app-android|app-harmony|app-ios <项目 Windows 路径> [deviceId] [额外参数...]" ;;
esac

[ -n "$cli" ] || die "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI"
[ -n "$project_win" ] || die "缺少项目路径"

# 允许 just ... -- 额外参数 的写法；直接跟 -xxx 时视为 launch 参数（无 deviceId）
device_id=""
if [ $# -gt 0 ]; then
	case "${1-}" in
	-- | -*) : ;;
	*)
		device_id="$1"
		shift
		;;
	esac
fi

# -- 只是参数分隔符，不传给 cli
[ "${1:-}" = "--" ] && shift

device_id="$(bash "$script_dir/hbx-device.sh" "$cli" "$device_platform" "$device_id")" || exit 1

# 自定义基座等 launch 参数由调用方追加；这里只补齐默认的调试必需项
echo "调试目标：$launch_platform"
echo "设备    ：$device_id"
echo "项目    ：$project_win"

exec "$cli" launch "$launch_platform" --project "$project_win" --deviceId "$device_id" "$@"
