# AGENTS.md — 项目工作约定

## 提交与推送（必须遵守）
- **每个任务完成后**：执行 `git add -A` → 创建清晰的 commit（提交信息用中文概括变更要点）→ `git push` 到远程仓库（origin / main）。
- 除非用户明确要求暂停或拆分，任务完成节点以「已提交并推送」为准。
- 若 push 失败（网络 / 凭据问题），保留本地提交并明确告知用户，不要静默跳过。

## 项目概况
- magic-tools-lite：uni-app x 架构（`.uvue` / `.uts`，Vue3 组合式 API，原生渲染），支持 HarmonyOS / Android / iOS / Web。
- 不再依赖 uview-ui 与 uni_modules。
- 关键约定：
  - 页面根节点统一为 `<scroll-view style="flex:1">` 以支持整页滚动；
  - 每个 `<text>` 需显式设置 `color`；
  - 业务逻辑与类型放在同目录 `.uts` 模块，页面为 `.uvue`；
  - `ref` / `computed` 与页面生命周期（`onLoad`/`onShow` 等）无需 import。
- 本机 git 身份：bluefrog &lt;bluefrog.wu@gmail.com&gt;（已在仓库内配置）。
