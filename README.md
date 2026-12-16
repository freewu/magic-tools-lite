# magic-tools-lite（uni-app x）

一个基于 **uni-app x** 开发的常用工具应用合集，**44 个工具**全部本地计算（不联网、不登录、无广告），原生渲染，支持 **HarmonyOS / Android / iOS / Web** 等平台。

- 🌐 Web 在线版：<https://freewu.github.io/magic-tools-lite/>
- 📦 Web 离线包：见 [Releases](https://github.com/freewu/magic-tools-lite/releases) 里的 `magic-tools-lite-web-<版本>.zip`（解压到任意静态目录即可运行）

> uni-app x 是 uni-app 的下一代跨端引擎，使用 `.uvue` / `.uts`（Vue3 组合式 API + UTS 语言）编写，页面由各平台原生组件渲染。
> 本项目已从旧的 uni-app（Vue2 + uview-ui）架构迁移而来，不再依赖 uview-ui 与 uni_modules。

## 功能

> 共 **44 个工具**（应用商店入口数）：单位换算按长度 / 面积 / 容量 / 重量 / 温度 / 热量 / 压力 / 速度拆成 8 个工具，其余每项一个。

- 人民币大写（数字金额转中文大写）
- BMI 计算（支持 kg / 斤 / 磅，m / cm / ft 与单位换算、标准体重区间建议）
- 世界时间（北京 / 东京 / 伦敦 / 纽约 / 悉尼，按固定 UTC 偏移换算）
- 2027 放假安排查询
- 模糊昵称（Glitch / Zalgo 文字：强度 0~100% 滑块调节，可选「上方 / 穿过 / 下方」三类组合符，预设轻度 / 故障 / 损坏 / 诅咒一键套用，随机换一组，结果可复制，记住上次设置）
- 个人所得税（工资薪金；按累计预扣预缴法逐月算个税与到手，五险一金四项比例与缴费基数可改，涨幅月份一眼看出翻档，含全年个税 / 到手 / 适用税率与五险一金构成条）
- 房贷计算器（等额本息 / 等额本金；金额可切万元 / 元、期限可切年 / 月，逐期（或按年）拆分本金与利息并用双色条对比，给出总利息 / 总还款与本金·利息占比，明细可展开更多，记住上次输入）
- 复利计算器（本金 / 年利率 / 年限 / 复利频率 / 每期追加；到期本息 + 有效年利率，总投入 / 总收益 / 收益率与逐年增长表）
- 常用编码（Base64 / URL / Unicode 转义 / HTML 实体 / 十六进制 / 二进制 / ROT13 七种方式编解码，UTF-8 字节口径并支持 emoji，全部编码一览可点行复制，记住上次选择）
- 摩斯码（ITU 标准码表编解码：文字 ↔ 点划、点划数与发送时长估算、按 20 WPM 播放点划音、字母 / 数字 / 标点速查表可点按追加、反向回填；输出可选标准「. -」/ 短长「· −」/ 数字「1 0」三种常见写法，速查表随写法切换，解码时三种写法与全角点划都能自动识别）
- 图片分割（把一张图按 2 / 3 / 4 / 6 / 9 份切成整齐小图：2 / 3 / 6 份可选左右或上下（横竖）方向，预览按原图布局叠加分割线与序号；宽高除不尽时余数按四舍五入分给前几块，各块最多差 1 像素、拼回去与原图完全一致；支持 PNG / JPEG（0.92）、每块输出宽度等比缩放、文件名前缀清理与顺序 / 行列两种编号，逐块或一键保存，记住上次设置）
- 日期天干地支（日干支逐日连续；可只填年份查干支纪年与生肖）
- 生肖年龄（输入年份查生肖 / 干支 / 虚岁 / 周岁与下一个本命年；选生肖列出近 100 年该生肖年份并回填查年龄，附十二生肖速查表与六合 / 三合 / 相冲，记住上次选择）
- 安全期计算（日历法，排卵日 / 危险期 / 安全期）
- 预产期计算（末次月经 + 280 天，孕周 / 星座）
- 利率计算（存款单利：本金 × 年利率 × 存期）
- 历史朝代（年份查询 + 朝代年表）
- 退休年龄（渐进式延迟法定退休年龄测算；选出生年月与人员类别，给出法定退休时间、还需奋斗多久、法定退休年龄、当年最低缴费年限与前后 3 年弹性区间，记住上次选择）
- 退休金计算（养老金测算：当前年龄 / 预计退休年龄 / 已缴费年限 / 月缴费工资 / 当地社平工资 / 账户余额，按月复利滚动账户并给出基础养老金与个人账户养老金、替代率与计发明细）
- 抽奖转盘（自定义奖项：权重概率 / 单项配色 / 边框色，音效与震动可关，中奖记录本地保存）
- 血型遗传（ABO 遗传概率估算）
- 车牌城市（省份简称 + 字母查归属地）
- 身份证号码解析（18 位校验位 / 出生 / 性别）
- 单位换算 8 件套（长度 / 面积 / 容量 / 重量 / 温度 / 热量 / 压力 / 速度；公制 / 英制 / 市制分组、常见参照物一键代入（按体系配色，仅显示名称）、点击结果复制；设置页可配常见参照物开关，并按换算类型分别设置默认体系 / 单位 / 结果体系）
- 基础代谢（Mifflin-St Jeor 公式：BMR + 各活动水平 TDEE）
- 时薪计算（双休 / 大小周 / 996 / 995，chip 直接标出月工作天数；时薪 / 日薪 / 月工时与算式说明，点制度自动填每日工时，历史记录按金额差额对比并可点按回填）
- 计时器（毫秒精度 00:00:00.000，开始 / 暂停 / 继续 / 结束，可不停表「记一笔」，历史记录带平均·最快·最慢统计）
- 保质期计算器（生产日期 + 保质期时长（天 / 周 / 月 / 年）推算到期日与剩余 / 已过天数，日历顺延会自动回退月末；给到期进度条与新鲜 / 临近到期 / 已过期状态，常用档位一键代入，记住上次输入）
- 亲戚关系（逐步点选爸爸 / 妈妈 / 老公 / 老婆 / 儿子 / 女儿 / 哥哥 / 弟弟 / 姐姐 / 妹妹 共 4 层，查该关系的称谓与对方反过来怎么称呼我；另可按称谓反查关系链并一键回填。称谓数据由开源库 mumuy/relationship 批量生成内置，离线可用）
- 月相日历（按月看 8 种月相：新月 / 峨眉月 / 上弦月 / 盈凸月 / 满月 / 亏凸月 / 下弦月 / 残月，月历格带月相 emoji、今天高亮，点某天看月龄 / 照明度 / 下次朔望时刻；朔望用 Meeus 第 49 章公式推算，误差约 2 分钟，记住上次浏览的月份）
- 大模型显存（推理 / 训练两套公式：权重 + KV Cache + 激活框架开销 + 预留余量，训练再加梯度 / AdamW 优化器状态 / 激活；支持 10 个模型预设、FP32 / BF16 / FP8 / INT4 权重精度、KV 精度、上下文与并发、张量并行 TP 均分、单卡显存档位与最大并发估算，记住上次输入）
- 二维码生成（纯本地字节模式编码，四档纠错与自动掩码；内置网址 / 邮箱 / WIFI 示例）
- 罗马数字（1–3999 双向转换、速查表与规则说明）
- 时间转换（10 / 13 / 16 位时间戳、日期字符串互转；输出时间戳、ISO 8601、RFC 2822、UTC、本地时间、星期、时区、距今，以及 GPS / 北斗 / 伽利略的周 + 周内秒、格洛纳斯 UTC+3 时间、儒略日 JD / MJD；12 个快捷时间一键填入，点任意结果行复制，记住上次输入）
- RAID 容量（RAID0 / 1 / 5 / 6 / 10 / 50 / 60 / JBOD 八种级别的可用容量、裸容量、冗余与热备开销、利用率、容错能力；支持 TB / GB 单盘容量与十进制 → TiB 系统内容量折算，热备盘自动扣除，RAID50 / 60 按完整分组计算并提示未参与阵列的磁盘，盘数与分组非法时给出中文提示，附级别对照表与常见配置一键代入）
- 带宽时延积（带宽 × 往返时延算出 BDP，给出比特 / 字节 / KB / MB / GB 五种口径与 TCP 窗口下限（1× / 2× BDP 建议值）、计算过程拆解；支持 bit/s / Kbit/s / Mbit/s / Gbit/s 与 4 组常见链路示例，附典型 RTT 与典型带宽参考表，点任意结果行复制，记住上次输入）
- NVR 存储（摄像头数量 / 每台码率 / 每天录像小时 / 保存天数估算录像容量，输出总容量 GB · TB · TiB、单路每天与单路总计、全部每天用量、写入速率，并按 8 / 16 / 18 TB 标称容量给出硬盘块数；内置 4 组常见配置与 H.264 · H.265 码率参考表，点任意结果行复制，记住上次输入）

## 项目结构

```
├── App.uvue            # 应用入口组件
├── main.uts            # 应用启动（createSSRApp）
├── manifest.json       # 应用配置（uni-app x）
├── pages.json          # 页面路由与 tabBar 配置
├── pages
│   ├── appstore        # 应用商店（tab 首页，支持搜索 / 置顶 / 取消置顶，lib.uts 存取置顶状态与关键字过滤）
│   ├── ad              # 广告页（占位，暂时隐藏：未注册到 pages.json / tabBar）
│   ├── settings        # 设置页（tab：BMI 默认单位）
│   ├── about           # 关于页（tab：应用说明 + 更新记录）
│   └── app
│       ├── rmb-converter   # 人民币大写（lib.uts 为转换逻辑）
│       ├── bmi             # BMI 计算（lib.uts / data.uts）
│       ├── holiday2027     # 2027 放假（data.uts 安排数据 / calendar.uts 日历网格与标注）
│       ├── world-time      # 世界时间
│       ├── fuzzy-nickname  # 模糊昵称（lib.uts / data.uts）
│       ├── income-tax      # 个人所得税（lib.uts：累计预扣逐月明细 / 五险一金比例 / 记住上次输入）
│       ├── mortgage        # 房贷计算器（lib.uts：逐期还款计划 / 年度汇总 / 条长比例 / 记住上次输入）
│       ├── compound-interest # 复利计算器（lib.uts：频率枚举 / 普通年金追加 / 有效年利率 / 逐年表 50 年上限 / 记住上次输入）
│       ├── codec            # 常用编码（lib.uts：UTF-8 字节往返 / Base64 手写码表 / RFC 3986 / HTML 实体表 / ROT13）
│       ├── morse            # 摩斯码（lib.uts：ITU 码表 / 编解码与容错归一 / 三种写法输出 / ITU 单位计时与音序列；audio.uts：点划音播放）
│       ├── ganzhi            # 日期天干地支（lib.uts）
│       ├── zodiac-age        # 生肖年龄（lib.uts：年份 ↔ 生肖 / 干支互查、虚岁 / 周岁、六合三合相冲、近 100 年列表）
│       ├── safe-period       # 安全期计算（lib.uts）
│       ├── due-date          # 预产期计算（lib.uts）
│       ├── rate-calc         # 利率计算（lib.uts）
│       ├── dynasties         # 历史朝代（lib.uts / data.uts）
│       ├── retirement-age    # 退休年龄（lib.uts：延迟月数 / 弹性区间 / 最低缴费年限 / 记住上次选择）
│       ├── pension           # 退休金计算（lib.uts：国发〔2005〕38 号口径 / 计发月数表 / 账户按月复利 / 增长假设可收起）
│       ├── lucky-wheel       # 抽奖转盘（lib.uts 奖项·权重·记录·转盘几何 / audio.uts 音效与震动）
│       ├── blood-type        # 血型遗传（lib.uts）
│       ├── plate-city        # 车牌城市（lib.uts / data.uts）
│       ├── id-card           # 身份证号码解析（lib.uts）
│       ├── convert           # 单位换算（catalog.uts 数据模型 / catalogs.uts 8 套数据 / prefs.uts 按类型保存的偏好 / blocks.uts 设置页分块数据 / convert.uvue 通用页）
│       ├── bmr               # 基础代谢（lib.uts）
│       ├── hourly            # 时薪计算（lib.uts：制度驱动天数与工时 / 算式说明 / 历史记录回填与单条删除 / 记住上次输入）
│       ├── qrcode            # 二维码生成（lib.uts：字节模式编码 / Reed-Solomon / 掩码优化）
│       ├── timer             # 计时器（lib.uts：毫秒格式化 / 历史记录与统计）
│       ├── shelf-life        # 保质期计算器（lib.uts：日序号日期运算 / 日历顺延 / 到期进度与状态）
│       ├── relationship      # 亲戚关系（lib.uts + rel-data.uts：关系链 ⇄ 称谓查表，数据由 mumuy/relationship 生成）
│       ├── moon-phase        # 月相日历（lib.uts：Meeus 朔望公式 / 月龄与照明度 / 月历网格）
│       ├── vram              # 大模型显存（lib.uts：权重 / KV Cache / 训练各项显存与多卡均分估算）
│       ├── image-split       # 图片分割（lib.uts：份数 / 方向展开、像素矩形切分与余数分配、输出命名 / 缩放、预览分割线与序号、记住设置）
│       ├── roman-numeral     # 罗马数字（lib.uts：1–3999 双向转换与校验、速查表数据）
│       ├── time-convert      # 时间转换（lib.uts：自实现的输入解析与公历 / JD 换算、闰秒表、GPS·北斗·伽利略周秒、各类格式化）
│       ├── raid-calc         # RAID 容量（lib.uts：各级别可用容量 / 冗余 / 利用率、TB→TiB 折算、分组与盘数校验、容量格式化）
│       ├── bdp-calc          # 带宽时延积（lib.uts：BDP 与字节 / 1024 进制折算、TCP 窗口建议、公式拆解、参考数据）
│       └── nvr-calc          # NVR 存储（lib.uts：单路 / 总容量估算、GB→TiB 折算、写入速率、硬盘块数、码率参考）
├── common              # 公共模块（format.uts：数字 / 金额格式化）
├── components          # 公共组件（app-menu.uvue：工具页底部菜单，复制 tabBar 三项）
├── scripts            # justfile 配套脚本（路径转换 to-posix / to-win / 图标生成 gen-pin-icons.py / 音效生成 gen-wheel-audio.py·gen-morse-audio.py / 亲戚数据生成 gen-relationship-data.mjs / HBuilderX 定位与就绪 / 安装 apk·ipa / 发版 release-web.sh / 项目自检 check.mjs）
├── .github            # GitHub Actions：pages.yml（Release 的 Web zip → GitHub Pages 部署）+ release-notes（各版本发布说明）
└── static             # 图片与音频资源（tabBar 图标 8 张 + 置顶图钉 2 张 + 示例图片 sample-split.png + audio/tick.wav·win.wav，后两者分别由 gen-pin-icons.py / gen-wheel-audio.py 生成）
```

## 快速开始（just）

项目使用 [just](https://github.com/casey/just) 统一管理常用命令。

前置条件：

- 安装 [just](https://github.com/casey/just#installation)；
- 安装 HBuilderX（uni-app x 版）与 Node.js；
- 若 HBuilderX 不在常见安装目录，设置环境变量 `HBUILDERX_HOME` 指向 HBuilderX 根目录（含 `cli.exe`），或 `HBUILDERX_CLI` 直接指向 `cli.exe`。

```shell
just                 # 显示全部命令说明（按 环境 / 运行·调试 / 安装 / 发行·打包 / 维护 分组）
just doctor          # 检查 just / HBuilderX / node / git 环境（含 HarmonyOS 工具链）
just open            # 启动 HBuilderX 并打开本项目

just run-web         # 运行到 Web（可传浏览器：just run-web Chrome）
just run-android     # 运行到 Android
just run-harmony     # 运行到 HarmonyOS
just run-ios         # 运行到 iOS
# 通用形式：just launch web|app-android|app-harmony|app-ios [-- 额外参数]

just publish-web     # 发行 Web（unpackage/dist/build/web）
just pack-web        # 只把 Web 产物打成 zip（unpackage/release/magic-tools-lite-web-<版本>.zip）
just release-web     # 发行 Web + 发 GitHub Release（触发 Action 自动部署到 GitHub Pages）
just publish-wgt app-android  # 制作 wgt 资源包（可用于 app-ios / app-harmony）
just pack android --android.packagename com.example.app --android.androidpacktype 1  # 云打包（需先配 appid）
just pack-harmony    # HarmonyOS 本地打包

just debug-android         # 编译 + 安装调试基座并启动（自动选唯一设备）
just debug-android de8da692            # 指定设备
just debug-android "" --cleanCache true  # 透传 launch 参数（走 -- 亦可）
just debug-harmony         # 同上，HarmonyOS
just debug-ios             # 同上，iOS（模拟器加 -- --iosTarget simulator）

just logcat app-android    # 查看运行日志
just devices android       # 查看设备列表
just screenshot app-android shot.png  # 截图

just install-android       # 安装 APK 到 Android 模拟器 / 真机（自动选设备与最新 apk）
just install-android unpackage/release/apk/app.apk de8da692   # 指定安装包与设备
just install-ios app.ipa   # 安装 IPA 到 iOS 真机

just check           # 结构自检（路由 / 图标 / text 颜色 / import 路径）
just clean           # 清理 unpackage 构建产物
just commit "feat: xxx"  # git add -A + commit + push
```

> `just` 的 `launch`/`run-*` 默认以纯 CLI 模式运行，会自动启动 HBuilderX；需要 IDE 界面接管时加 `--ui true`。

### Web 在线版与发版（GitHub Release → Pages）

- 在线体验：<https://freewu.github.io/magic-tools-lite/>（Web 版，手机/电脑浏览器均可）
- 发版流程：改 `manifest.json` 的 `versionName` / `versionCode`（同步 `pages/about/data.uts` 更新记录）→ 提交推送 → `just release-web`。
  - 脚本会发行 Web、打成 `magic-tools-lite-web-<版本>.zip`、打 tag `v<版本>` 并创建 GitHub Release（上传 zip）；
  - Release 发布后 `.github/workflows/pages.yml` 自动把该 zip 解压部署到 GitHub Pages（首次需在仓库 Settings → Pages 把 Source 设为「GitHub Actions」）。
- Web 产物使用 `web.router.base: "./"`（hash 路由 + 相对路径），zip 解压到任意目录 / 任意子路径都能直接运行。

### 首次云打包：先获取 AppID

`just pack android|ios` 是云打包，需要项目自己的 AppID；appid 由 DCloud 分配给具体项目，**不能本地生成**。manifest.json 的 `appid` 为空时，`just pack` 会在启动 HBuilderX 之前直接拦截并提示。获取方式：

1. HBuilderX 打开本项目的 `manifest.json`（可视化界面）；
2. 进入「基础配置」→「uni-app 应用标识（AppID）」，点右侧「重新获取」；
3. 需登录 DCloud 账号（菜单 `文件 → 登录`）；
4. 获取成功后 appid 会自动写入 manifest.json，再执行 `just pack android` 即可。

`just check` 也会就 appid 为空给出一条警告（不影响 Web / 运行调试）。

> `debug-android` / `debug-harmony` / `debug-ios` 走 HBuilderX CLI 的 `launch`，即「编译 → 安装调试基座 → 启动到设备」一条龙，不传 `deviceId` 时自动选唯一设备（多台会列出来让你指定）；`install-*` 则是把已有的 apk/ipa 装到设备上，二者互补。首次运行会自动下载并安装 HBuilderX 的 uts Android 运行扩展，耗时较长。若设备端拒绝安装（如小米报 `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user`），需在手机上开启「USB 安装 / 通过 USB 安装应用」并在弹窗中点允许。

> `install-android` / `install-ios` 走 HBuilderX CLI 的 `install apk|ipa`：不传安装包时自动取 `unpackage` 下最新的 `.apk` / `.ipa`；不传 `deviceId` 时若只连了一台设备（模拟器或真机）自动使用，多台会列出列表让你指定。注意 CLI 即使 adb 报错也返回 0，脚本已额外检查输出关键词以判定真实结果。

### HarmonyOS 工具链（DevEco Studio）

`run-harmony` / `pack-harmony` 依赖 HBuilderX 的 `harmony.devTools.path`，它必须指向 **DevEco Studio 安装目录**（含 `bin/devecostudio64.exe`、`tools/`、`sdk/`、`jbr/`）；指向 **HarmonyOS Command Line Tools**（只有 `bin/hvigorw.bat`、`sdk/`、`tool/`）会报 `Not found harmony toolchain`。

```shell
just harmony-check   # 校验 harmony.devTools.path 与所需文件是否齐全
just doctor          # 同时输出该检查结果
```

修改位置：HBuilderX → 工具 → 设置 → 运行配置 → HarmonyOS 开发工具路径；或直接改 `%APPDATA%\HBuilder X\user\settings.json` 后重启 HBuilderX。

### Windows 下的路径兼容（PowerShell / Git Bash / WSL）

`justfile` 用 bash 执行命令，Windows 上会命中 Git Bash 或 WSL 的 `bash`。Windows 原生路径（`D:\env\bin\just.exe`）在这两种 bash 里都不能直接执行，因此项目统一用 `scripts/to-posix.sh` 转换：

- WSL：`D:\a\b` → `/mnt/d/a/b`
- Git Bash：`D:\a\b` → `/d/a/b`
- Linux / macOS：原样输出

反方向（POSIX → Windows，供 `cli.exe` 等 Windows 程序使用）由 `scripts/to-win.sh` 处理，`install-android` 传 `--file` 时即走这条转换。

`just`、`doctor` 以及 `find-hbuilderx.sh`、`check-harmony.sh`、`hbx-ready.sh`、`hbx-install.sh` 都走这套转换，无需手动设置。

此外，WSL 每次启动会打印 `wsl: 检测到 localhost 代理配置，但未镜像到 WSL`，这是 WSL 自身提示（与项目无关）。要消除它可在 `%USERPROFILE%\.wslconfig` 中加入 `[wsl2]` + `autoProxy=false`，或把系统代理改为非 localhost 地址。

## 运行方式（HBuilderX 图形界面）

使用 **HBuilderX（uni-app x 版）** 打开本目录：

1. 菜单 `运行 -> 运行到手机或模拟器 -> 运行到鸿蒙模拟器 / Android 模拟器`（需配置好各平台开发环境）
2. 或 `运行 -> 运行到浏览器`（Web 端）
3. HarmonyOS 打包：`发行 -> 原生App-云打包`，平台勾选 HarmonyOS

> 注意：`manifest.json` 中的 `appid` 留空，首次打包时请在 HBuilderX 中获取并填入你自己的 appid。

## 开发约定（迁移要点）

- 页面为 `.uvue`，业务逻辑 / 类型放在同目录 `.uts` 文件中
- 页面均以 `<scroll-view style="flex:1">` 包裹以支持整页滚动（App 端页面默认不滚动）
- 使用 Vue3 组合式 API，`ref` / `computed` 与页面生命周期（`onLoad`/`onShow` 等）无需 import
- 每个 `<text>` 需显式设置 `color`；组件数据通过 `:value` + `@change` / `@input`（`UniPickerChangeEvent` / `UniInputEvent`）绑定
- 剪贴板写入使用 `uni.setClipboardData`（HarmonyOS 上读取剪贴板属敏感权限，写入无碍）

## 更新记录

按时间倒序（完整列表见应用内「关于 → 更新记录」或 `pages/about/data.uts`）：

- **2026.12.12**：应用商店支持搜索查询（按应用名 / 页面路径过滤，忽略大小写与空格，搜索时保留置顶排序）；新增「时间转换」（时间戳 / 日期字符串互转，含卫星导航与天文时间系统）、「RAID 容量」（八种 RAID 级别的可用容量、冗余与容错计算，含 TiB 折算与分组校验）、「带宽时延积」（BDP 与 TCP 窗口下限计算，含典型 RTT / 带宽参考）与「NVR 存储」（监控录像容量估算与硬盘块数推荐）
- **2026.12.08**：Web 在线版上线（GitHub Pages）；发版自动化 —— 改版本号即发 GitHub Release（Web zip）并由 Actions 自动部署；广告模块暂时隐藏
- **2026.11.25**：新增「罗马数字」「图片分割」
- **2026.11.24**：新增大模型显存 / 月相日历 / 亲戚关系；摩斯码支持三种写法
- **2026.11.23**：新增常用编码 / 摩斯码 / 生肖年龄 / 保质期计算器
- **2026.11.22**：新增计时器；个税、房贷、复利、退休年龄、退休金、时薪、抽奖转盘重做
- **2026.11.07 ~ 11.06**：单位换算 8 件套、基础代谢、时薪计算、二维码生成上线；应用商店置顶、世界时钟城市管理、BMI 与放假日历改版
- **2026.11.05**：justfile 统一管理运行 / 打包 / 自检 / 提交命令
- **2026.09.09**：新增个税 / 房贷 / 复利等 15 个应用
- **2026.09.05**：重构为 uni-app x 架构，新增 HarmonyOS 平台
- **2023.11.08**：最初版本（人民币大写 / 世界时钟 / BMI 计算器，uni-app + uview-ui）

## License

[MIT](./LICENSE)
