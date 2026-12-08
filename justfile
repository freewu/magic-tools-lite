# magic-tools-lite 常用命令（uni-app x）
#
# 依赖：just、HBuilderX（含 cli）、Node.js（仅 check 使用）
# HBuilderX 路径会自动探测，也可用 HBUILDERX_HOME / HBUILDERX_CLI 环境变量指定。
#
# 请在项目根目录执行 just（脚本中的项目路径基于当前工作目录）。
# 直接执行 just 即打印全部命令说明（分组排版，内容来自本文件各命令的注释与 [group]）。

set shell := ["bash", "-uc"]

# HBuilderX CLI 的 POSIX 路径（未安装时为空）
hbx := `bash scripts/find-hbuilderx.sh`

# 传给 HBuilderX CLI 的项目绝对路径（Windows 风格，兼容 WSL / Git Bash / Windows）
project_win := if os() == "windows" { justfile_directory() } else { `(wslpath -w "$PWD" 2>/dev/null || pwd)` }

# ---------------------------------------------------------------- 环境

# 显示全部命令说明（默认）
[group('环境')]
default:
	@bash scripts/just-help.sh "{{ just_executable() }}"

# 自检工具链、HBuilderX 路径与 git 状态
[group('环境')]
doctor:
	@echo "项目目录   : {{ justfile_directory() }}"
	@echo "HBuilderX : {{ if hbx == "" { "未找到（请设置 HBUILDERX_HOME / HBUILDERX_CLI）" } else { hbx } }}"
	@bash scripts/check-harmony.sh
	@echo "just      : $(just --version 2>/dev/null || echo 未安装（PATH 中找不到 just）)"
	@echo "node      : $(node -v 2>/dev/null || echo 未安装)"
	@echo "git       : $(git --version)"
	@echo ""
	@git status --short --branch

# 检查 HarmonyOS 工具链（harmony.devTools.path 指向 DevEco Studio 安装目录）
[group('环境')]
harmony-check:
	@bash scripts/check-harmony.sh --require

# 启动 HBuilderX（未运行时；以能否连上实例判断就绪，失败自动重试）
_ready:
	@if [ -z "{{ hbx }}" ]; then echo "未找到 HBuilderX CLI：请设置 HBUILDERX_HOME 或 HBUILDERX_CLI"; exit 1; fi
	@bash scripts/hbx-ready.sh "{{ hbx }}"

# 启动 HBuilderX 并确认 HarmonyOS 工具链可用（run-harmony / pack-harmony 前置）
_ready-harmony: _ready
	@bash scripts/check-harmony.sh --require

# 用 HBuilderX 打开本项目
[group('环境')]
open: _ready
	@"{{ hbx }}" project open --path "{{ project_win }}"

# 查看 HBuilderX 已导入的项目
[group('环境')]
projects: _ready
	@"{{ hbx }}" project list

# ---------------------------------------------------------------- 运行 / 调试

# 运行到指定平台：web / app-android / app-harmony / app-ios（额外参数原样透传）
[group('运行 / 调试')]
launch platform="web" *args: _ready
	@set -- {{ args }}; [ "${1:-}" = "--" ] && shift; exec "{{ hbx }}" launch {{ platform }} --project "{{ project_win }}" "$@"

# 运行到 Web（browser 可选 Built / Chrome / Edge / Safari / Firefox）
[group('运行 / 调试')]
run-web browser="Built": _ready
	@"{{ hbx }}" launch web --project "{{ project_win }}" --browser "{{ browser }}"

# 运行到 Android
[group('运行 / 调试')]
run-android: (launch "app-android")

# 打包安装到本机 Android 真机 / 模拟器并进入调试（自动选唯一设备；deviceId 可指定）
[group('运行 / 调试')]
debug-android deviceId="" *args: _ready
	@bash scripts/hbx-debug.sh "{{ hbx }}" app-android "{{ project_win }}" "{{ deviceId }}" {{ args }}

# 打包安装到本机 HarmonyOS 真机 / 模拟器并进入调试
[group('运行 / 调试')]
debug-harmony deviceId="" *args: _ready-harmony
	@bash scripts/hbx-debug.sh "{{ hbx }}" app-harmony "{{ project_win }}" "{{ deviceId }}" {{ args }}

# 打包安装到本机 iOS 真机 / 模拟器并进入调试（模拟器请加 -- --iosTarget simulator）
[group('运行 / 调试')]
debug-ios deviceId="" *args: _ready
	@bash scripts/hbx-debug.sh "{{ hbx }}" app-ios "{{ project_win }}" "{{ deviceId }}" {{ args }}

# 运行到 HarmonyOS
[group('运行 / 调试')]
run-harmony: _ready-harmony (launch "app-harmony")

# 运行到 iOS
[group('运行 / 调试')]
run-ios: (launch "app-ios")

# 查看运行日志（平台同上，可追加 deviceId）
[group('运行 / 调试')]
logcat platform="app-android" deviceId="": _ready
	@"{{ hbx }}" logcat {{ platform }} --project "{{ project_win }}" {{ if deviceId != "" { "--deviceId " + deviceId } else { "" } }}

# 列出设备：android / ios-iPhone / ios-simulator / app-harmony
[group('运行 / 调试')]
devices platform="android": _ready
	@"{{ hbx }}" devices list --platform "{{ platform }}"

# 截图到项目根目录
[group('运行 / 调试')]
screenshot platform="app-android" file="shot.png": _ready
	@"{{ hbx }}" screencap {{ platform }} --project "{{ project_win }}" --saveFile "{{ project_win }}/{{ file }}"

# ---------------------------------------------------------------- 安装

# 安装 APK 到 Android 模拟器 / 真机（不传 file 时取 unpackage 下最新的 apk；deviceId 可省略）
[group('安装')]
install-android file="" deviceId="": _ready
	@bash scripts/hbx-install.sh "{{ hbx }}" apk "{{ file }}" "{{ deviceId }}"

# 安装 IPA 到 iOS 真机（不传 file 时取 unpackage 下最新的 ipa；deviceId 可省略）
[group('安装')]
install-ios file="" deviceId="": _ready
	@bash scripts/hbx-install.sh "{{ hbx }}" ipa "{{ file }}" "{{ deviceId }}"

# ---------------------------------------------------------------- 发行 / 打包

# 发行 Web（产物：unpackage/dist/build/web）
[group('发行 / 打包')]
publish-web: _ready
	@"{{ hbx }}" publish web --project "{{ project_win }}"

# 只把 Web 产物打成 zip（unpackage/release/magic-tools-lite-web-<版本>.zip），不发布
[group('发行 / 打包')]
pack-web: _ready publish-web
	@bash scripts/release-web.sh --pack-only

# 发行 Web 并发布 GitHub Release（版本号取 manifest.json；Release 发布后自动部署到 GitHub Pages）
[group('发行 / 打包')]
release-web *args: _ready publish-web
	@set -- {{ args }}; [ "${1:-}" = "--" ] && shift; bash scripts/release-web.sh "$@"

# 制作 wgt 资源包（默认 app-android，可选 app-ios / app-harmony）
[group('发行 / 打包')]
publish-wgt platform="app-android": _ready
	@"{{ hbx }}" publish {{ platform }} --type wgt --project "{{ project_win }}"

# 生成本地打包资源 appResource（默认 app-android，可选 app-ios）
[group('发行 / 打包')]
publish-resource platform="app-android": _ready
	@"{{ hbx }}" publish {{ platform }} --type appResource --project "{{ project_win }}"

# 生成 HarmonyOS 本地打包资源
[group('发行 / 打包')]
publish-harmony-resource: _ready-harmony
	@"{{ hbx }}" publish app-harmony --type appResource --project "{{ project_win }}"

# 云打包：android / ios（打包参数见 README；需要 manifest.json 已配置 appid）
[group('发行 / 打包')]
pack platform="android" *args: _ready _check-appid
	@set -- {{ args }}; [ "${1:-}" = "--" ] && shift; exec "{{ hbx }}" pack --project "{{ project_win }}" --platform "{{ platform }}" "$@"

# HarmonyOS 本地打包
[group('发行 / 打包')]
pack-harmony: _ready-harmony
	@"{{ hbx }}" pack app-harmony --project "{{ project_win }}"

# 校验 manifest.json 的 appid（云打包前置）
_check-appid:
	@bash scripts/check-appid.sh

# ---------------------------------------------------------------- 维护

# 结构自检（页面路由 / tabBar 图标 / text 颜色 / import 路径）
[group('维护')]
check:
	@node scripts/check.mjs

# 清理构建产物（unpackage，含 release 里的 zip）
[group('维护')]
clean:
	rm -rf unpackage
	@echo "已清理 unpackage"

# 提交并推送（add -A + commit + push）
[group('维护')]
commit message:
	@git add -A
	@if git diff --cached --quiet; then echo "没有需要提交的变更"; else git commit -m "{{ message }}" && git push; fi
