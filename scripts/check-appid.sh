#!/usr/bin/env bash
# 校验 manifest.json 的 appid 是否已配置（云打包 / 云证书等必须）。
#
# appid 由 DCloud 分配给具体项目，无法本地生成，只能在 HBuilderX 中登录后「重新获取」。
# 由 justfile 的 pack（云打包）作为前置依赖调用：未配置时提前拦截并给出操作指引。
#
# 用法：scripts/check-appid.sh

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$script_dir/.." && pwd)"
manifest="$root/manifest.json"

if [ ! -f "$manifest" ]; then
	echo "错误：找不到 $manifest" >&2
	exit 1
fi

appid="$(sed -n 's/.*"appid"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$manifest" | head -n 1)"

if [ -n "${appid//[[:space:]]/}" ]; then
	exit 0
fi

cat >&2 <<'EOF'
manifest.json 的 appid 为空，云打包无法进行（AppID 由 DCloud 分配给具体项目，不能本地生成）。

获取方式（一次性，约 1 分钟）：
  1. HBuilderX 中打开本项目的 manifest.json（可视化界面）；
  2. 进入「基础配置」→「uni-app 应用标识（AppID）」，点右侧「重新获取」；
  3. 需要登录 DCloud 账号（菜单 文件 → 登录，或工具 → 设置 → 账号）；
  4. 获取成功后 appid 会自动写入 manifest.json，重新执行 just pack android 即可。

提示：just check 也会检查该项；登录后在 IDE 里点一次「重新获取」即可，无需手写 appid。
EOF
exit 1
