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

## 版本号与 Web 发布（GitHub Release + Pages）
- 版本号唯一来源：`manifest.json` 的 `versionName`；`versionCode` 按约定同步（主×100 + 次×10 + 修订，如 1.0.0 → 100、1.2.3 → 123）。
- **修改版本号时必须同步完成**：`pages/about/data.uts` 的更新记录（新增日期 + 条目）→ 提交推送 → 执行 `just release-web`。
- `just release-web` 一次做完：
  1. `publish-web` 用 HBuilderX 发行 Web 到 `unpackage/dist/build/web`；
  2. 打包为 `unpackage/release/magic-tools-lite-web-<version>.zip`（不带外层目录，解压即可用）；
  3. 校验工作区已推送（tag 必须指向远程已有提交）→ 打并推送 tag `v<version>`；
  4. `gh release create v<version>` 上传 zip 作为 Release 产物（本机需已 `gh auth login`）。
- Release 说明优先级：`--notes` > `--notes-file` > `.github/release-notes/v<version>.md` > 按 README 的「功能」小节自动生成。功能有增减时，顺手更新 `.github/release-notes/v<version>.md`（参考 `v1.0.0.md` 的分组写法）。
- Release 发布后，`.github/workflows/pages.yml` 自动触发：下载 Release 里的 web zip → 解压（补 `.nojekyll`）→ 部署到 GitHub Pages，在线地址 `https://<owner>.github.io/magic-tools-lite/`。也可在 Actions 页面手动 `workflow_dispatch` 并指定 tag 重新部署。
- 仓库设置（已完成）：Pages 的 Source = 「GitHub Actions」；`github-pages` 环境的部署分支策略已放开（`deployment_branch_policy=null`）——若被收紧成「仅保护分支」，release tag 会报 `Tag "vX.Y.Z" is not allowed to deploy to github-pages`。
- 只出 zip 不发布：`just pack-web`。发版失败要重来：`git tag -d v<version> && git push origin :refs/tags/v<version>` 后再执行。
- Web 相对路径由 `manifest.json` 的 `web.router.base: "./"`（hash 路由）保证，别改成绝对路径——否则 Pages 子路径下 `assets/` 与 `/static/` 资源会 404（`just check` 会提醒）。

## 项目概况
- magic-tools-lite：uni-app x 架构（`.uvue` / `.uts`，Vue3 组合式 API，原生渲染），支持 HarmonyOS / Android / iOS / Web。
- 不再依赖 uview-ui 与 uni_modules。
- 关键约定：
  - 页面根节点统一为 `<scroll-view style="flex:1">` 以支持整页滚动；
  - 每个 `<text>` 需显式设置 `color`；
  - 业务逻辑与类型放在同目录 `.uts` 模块，页面为 `.uvue`；
  - `ref` / `computed` 与页面生命周期（`onLoad`/`onShow` 等）无需 import。
- 本机 git 身份：bluefrog &lt;bluefrog.wu@gmail.com&gt;（已在仓库内配置）。
