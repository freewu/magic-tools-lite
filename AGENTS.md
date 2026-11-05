# AGENTS.md — 项目工作约定

## 命令管理（just）
- 项目根目录的 `justfile` 统一管理运行、发行、打包、自检与提交命令；执行 `just` 查看全部命令。
- 提交前建议先运行 `just check`（校验 pages.json 路由、tabBar 图标、`<text>` 颜色与本地 import 路径）。
- HBuilderX 路径会自动探测；找不到时用 `HBUILDERX_HOME`（HBuilderX 根目录）或 `HBUILDERX_CLI`（cli 绝对路径）指定。
- 提交也可使用 `just commit "提交信息"`（等价于 add -A + commit + push）。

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
