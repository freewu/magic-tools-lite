# magic-tools-lite 常用命令（uni-app x）
#
# 依赖：just、HBuilderX（含 cli）、Node.js（仅 check 使用）
# HBuilderX 路径会自动探测，也可用 HBUILDERX_HOME / HBUILDERX_CLI 环境变量指定。
#
# 请在项目根目录执行 just（脚本中的项目路径基于当前工作目录）。
# 直接执行 just 即可查看全部命令。

set shell := ["bash", "-uc"]

# HBuilderX CLI 的 POSIX 路径（未安装时为空）
hbx := `bash scripts/find-hbuilderx.sh`

# 传给 HBuilderX CLI 的项目绝对路径（Windows 风格，兼容 WSL / Git Bash / Windows）
project_win := if os() == "windows" { justfile_directory() } else { `(wslpath -w "$PWD" 2>/dev/null || pwd)` }

# 列出所有命令
default:
	@"{{ just_executable() }}" --list

# 自检工具链、HBuilderX 路径与 git 状态
doctor:
	@echo "项目目录   : {{ justfile_directory() }}"
	@echo "HBuilderX : {{ if hbx == "" { "未找到（请设置 HBUILDERX_HOME / HBUILDERX_CLI）" } else { hbx } }}"
	@echo "just      : $("{{ just_executable() }}" --version)"
	@echo "node      : $(node -v 2>/dev/null || echo 未安装)"
	@echo "git       : $(git --version)"
	@echo ""
	@git status --short --branch

# 启动 HBuilderX（未运行时）
_ready:
	@if [ -z "{{ hbx }}" ]; then echo "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI"; exit 1; fi
	@"{{ hbx }}" open

# 用 HBuilderX 打开本项目
open: _ready
	@"{{ hbx }}" project open --path "{{ project_win }}"

# 查看 HBuilderX 已导入的项目
projects: _ready
	@"{{ hbx }}" project list

# 运行到指定平台：just launch web|app-android|app-harmony|app-ios [额外参数]
launch platform="web" *args: _ready
	@set -- {{ args }}; [ "${1:-}" = "--" ] && shift; exec "{{ hbx }}" launch {{ platform }} --project "{{ project_win }}" "$@"

# 运行到 Web（browser 可选 Built / Chrome / Edge / Safari / Firefox）
run-web browser="Built": _ready
	@"{{ hbx }}" launch web --project "{{ project_win }}" --browser "{{ browser }}"

# 运行到 Android
run-android: (launch "app-android")

# 运行到 HarmonyOS
run-harmony: (launch "app-harmony")

# 运行到 iOS
run-ios: (launch "app-ios")

# 发行 Web（产物：unpackage/dist/build/web）
publish-web: _ready
	@"{{ hbx }}" publish web --project "{{ project_win }}"

# 制作 wgt 资源包：just publish-wgt [app-android|app-ios|app-harmony]
publish-wgt platform="app-android": _ready
	@"{{ hbx }}" publish {{ platform }} --type wgt --project "{{ project_win }}"

# 生成本地打包资源（appResource）：just publish-resource [app-android|app-ios]
publish-resource platform="app-android": _ready
	@"{{ hbx }}" publish {{ platform }} --type appResource --project "{{ project_win }}"

# 生成 HarmonyOS 本地打包资源
publish-harmony-resource: _ready
	@"{{ hbx }}" publish app-harmony --type appResource --project "{{ project_win }}"

# 云打包：just pack android|ios [打包参数，见 README]
pack platform="android" *args: _ready
	@set -- {{ args }}; [ "${1:-}" = "--" ] && shift; exec "{{ hbx }}" pack --project "{{ project_win }}" --platform "{{ platform }}" "$@"

# HarmonyOS 本地打包
pack-harmony: _ready
	@"{{ hbx }}" pack app-harmony --project "{{ project_win }}"

# 查看运行日志：just logcat app-android|app-harmony|app-ios|web [deviceId]
logcat platform="app-android" deviceId="": _ready
	@"{{ hbx }}" logcat {{ platform }} --project "{{ project_win }}" {{ if deviceId != "" { "--deviceId " + deviceId } else { "" } }}

# 列出设备：just devices android|ios-iPhone|ios-simulator|app-harmony
devices platform="android": _ready
	@"{{ hbx }}" devices list --platform "{{ platform }}"

# 截图到项目根目录
screenshot platform="app-android" file="shot.png": _ready
	@"{{ hbx }}" screencap {{ platform }} --project "{{ project_win }}" --saveFile "{{ project_win }}/{{ file }}"

# 结构自检（页面路由 / tabBar 图标 / text 颜色 / import 路径）
check:
	@node scripts/check.mjs

# 清理构建产物（unpackage）
clean:
	rm -rf unpackage
	@echo "已清理 unpackage"

# 提交并推送：just commit "提交信息"
commit message:
	@git add -A
	@if git diff --cached --quiet; then echo "没有需要提交的变更"; else git commit -m "{{ message }}" && git push; fi
