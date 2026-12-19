# 更新记录 (Changelog)

本项目遵循 [语义化版本 (SemVer)](https://semver.org/lang/zh-CN/) 规范记录每个正式版本的变更，并在每次发布 GitHub Release 时同步更新本文件。

完整安装包与历史版本请前往 [**GitHub Releases**](https://github.com/liquor8486/az/releases)。

---

## [Unreleased]

---

## [v0.2.0] · 2026-12-19（一期正式版）

完成 AZ 一期核心改版（第 1–6 步），确立极简五栏架构，打通离线核心 2000 词 FSRS 背词、前 10 关系统闯关学习、前台计时与自动打卡日历闭环。

### 新增与改版
- **五栏底部导航与「今日」首屏重构**：
  - 统一底部五栏导航（**今日 / 学习 / 单词 / 真题 / 我的**），默认打开「今日」页。
  - 「今日」页接入真实本地数据（连续打卡天数、今日学习时长、今日单词数、累计单词与累计时长），四行「今日任务」（新词 / 复习 / 学习关卡 / 听力）全部接真并直达对应学习场景；「拍照识词」按钮占位提示「二期开放」；旧博客入口从界面下线（保留代码）。
- **离线核心 2000 词库数据层（ECDICT MIT 底座）**：
  - 按词频 + 四六级标记从 ECDICT 全量 77 万行词表中筛选核心 **2000 词** 随应用离线打包（`assets/lexicon/core_2000.json`，版本 `2026.12.2`，含释义分段去重与标准国际音标清洗），新增生成与校验脚本（`tools/build_ecdict_lexicon.dart`、`tools/validate_lexicon.dart`）。
  - `az_content.db` 升级至 Schema v2，`CoreLexiconLoader` 通过版本号独立管理词库升级，严格不触碰 `az_user.db` 用户学习进度。
- **单词学习闭环与 FSRS-4.5 间隔复习**：
  - 新增「单词」页、「单词卡」（一屏一词、Edge Neural TTS 发音、词性、去重释义、「例句待补充」占位、一键加入/移出生词本）与「生词本」列表（点击直达卡片复习）。
  - 接入开源 **FSRS-4.5 官方默认 17 权重参数**（忘了 / 模糊 / 记得三档评价），`az_user.db` 无损升级至 Schema v3 持久化 FSRS 状态与每日新词量（默认 `20`，可在「我的 → 设置 → 学习」调整），同步纳入 `.azbackup.json` 跨端备份。
- **「学习」板块闯关路径（前 10 关完整可用 + 底部精听）**：
  - 按 **48 国际音标（第 1–4 关，覆盖全部 48 音标且每音标可点读）→ 拼读规则（第 5–6 关）→ 核心词性（第 7–8 关）→ 句子成分（第 9 关）→ 一般现在时/现在进行时（第 10 关）** 顺序编排；每关含简洁讲解 + 选择/填空小练习 + 过关测验解锁下一关，未解锁灰显；第 11–14 关目录占位标注「待更新」。
  - 底部完整保留「精听」入口（著名英语演讲 + 0.5x–2.0x 变速不变调缓慢听力）。
- **前台场景计时、自动打卡与当月学习日历**：
  - 新增 `ForegroundStudyTimer`，仅在单词卡、学习关卡、精听三个场景前台计时，切后台立即暂停，退出场景一次性结算；移除单次作答假时长。
  - 当天完成任意一项今日任务即按本地自然日自动打卡（无手动补卡）；「我的」页新增 **当月学习日历**（仅显示当月日期与本月已打卡/未打卡月度汇总，不按周拆），与今日页数据 100% 同源；备份导出与多端合并按日去重绝不算重打卡天数。
- **应用内更新增强**：GitHub API 返回 HTTP 403 限流时自动降级为 `/releases/latest` 302 重定向解析，保障更新检查稳定可用。

### 已知限制与签名说明
- **Android APK 签名状态**：`AZ-android.apk` 当前使用 **Debug 调试签名（`signingConfigs.debug`）** 构建，尚未配置正式 Release 签名密钥。
- **规划中功能（未包含在本版）**：拍照识词（二期开放）、真题模块、AI 陪练与词库例句/记忆法补充、学习路径第 11–14 关、云端自动同步（WebDAV）。

---

## [v0.1.1] · 2026-12-14

### 独立设置中心与应用内安全更新
- **拆分独立「设置」页（`/settings`）与纯粹「个人中心」（`/profile`）**：
  - 个人中心收口聚焦于 **个人资料、学习统计看板、收藏与学习记录** 三大个人学习资产模块。
  - 新增独立「设置」入口（桌面侧栏、底栏快捷齿轮、移动端顶栏与个人中心快捷跳转），内部按标准划分为 **外观、音频、学习、AI、数据、关于与更新** 六大分组，完整承接并扩展全部既有设置项与本地存储语义。
- **应用内流式下载更新、SHA-256 严格校验与自动拉起安装**（`lib/core/update/app_update_service.dart`）：
  - 更新模块置于「设置 → 关于与更新」顶部，展示**当前版本、最新版本、上次检查时间**，并新增本地持久化的 **「启动时自动检查更新」** 开关（默认开启）及新版导航提示角标。
  - 点击「下载更新」直接在应用内流式下载当前平台安装包（Windows：`AZ-Setup-x64.exe`；Android：`AZ-android.apk`），实时渲染进度条、`已下载 / 总大小` 并支持中途取消并清理临时文件。
  - 下载完成后自动拉取该版本 `SHA256SUMS.txt` 比对文件 SHA-256；校验通过后自动拉起安装（Windows 启动安装向导，Android 通过 `FileProvider` 调起系统安装界面并兼容未知来源授权引导）；校验或下载失败均明确展示错误原因并支持一键重试。
- **动态读取平台包版本号**：引入 `package_info_plus` 从平台包元数据动态读取真实版本与构建号，彻底移除写死的 `kAzAppVersion` 常量；`pubspec.yaml` 升级至 `0.1.1+2`。

### 视觉与全模块交互重构（Editorial Acoustic Studio）
- **三层建筑光学界面与定制控件体系**（`lib/app/theme/az_theme.dart` + `lib/core/design/`）：
  - 建立 **外框 (`#F0F2F5` / `#0D0F12`) → 圆角内嵌工作台 (`#F8F9FB` / `#13161B`) → 瓷白/石板悬浮面板 (`#FFFFFF` / `#1A1E25`)** 三层亮度阶梯，全量采用 **1px 精密切割微边线**，并与 Windows 11 原生 DWM 标题栏零接缝同色融合。
  - 自研全套桌面级触感原语（`AzSurfaceCard`、`AzKeycapButton`、`AzSegmentedControl`、`AzPopupSelect`、`AzSettingRow`、`AzMarkdownView` 与 60fps 实时谐波频谱组件 `AzAcousticWaveform`），彻底消除简陋的原生 Material 下拉框与粗糙列表项。
- **全路由交互式工作区落地（彻底移除空白占位页；独立「趣味词库」模块按计划暂缓下线）**：
  - **今日工作台 (`/home`)**：Georgia 衬线精研词卡（含真实例句一键朗读、趣味记忆/词根双切、生词本与掌握度实时同步）+ 内嵌声学示波器的语音试听室 + 经典演讲双语精听精选 + 2×2 体系化课程矩阵，1280×720 首屏完整呈现零裁切。
  - **语言基石 (`/phonetics`, `/pos`, `/grammar`)**：74 音素/字母分类检索与口型舌位检视器、八大词性专题与两级系统语法章节树（支持 Markdown 对比表精排、双语例句点读与完课打卡）。
  - **翻译与 AI (`/translator`)**：DeepSeek 双语精译句法拆解与 AI 口语陪练导师（未配置 Key 时亦提供完整双语拆解示例与朗读）。（注：独立「趣味词库工作坊」`/vocabulary` 暂缓制作，已从导航与路由移除，底层同步表结构保留。）
  - **精听与阅读 (`/speeches`, `/listening`, `/blog`)**：三篇传世演讲逐句时间轴精听（支持中英对照 / 纯英盲听 / 看中回译与金句收藏）、0.70x→1.00x→1.25x 三步变速缓慢听力靶场、方法论精读专栏。
  - **模块化个人中心 (`/profile`)**：将原单文件重构拆分为 4 个高内聚子组件，升级驻留式 24kHz 声学频谱播控栏（支持波形点击拖拽 Seek 与三档倍速直切），并补齐 UI 原语组件测试（`18/18` 单测全绿）。

### 仓库与发版体验优化
- 新增应用内检查更新能力（`AppUpdateService` + 个人中心「软件版本与更新」卡片 + 导航栏新版提示角标）：启动时静默查询 GitHub Releases 最新正式版，有新版时按当前平台提供下载直链与更新摘要。
- 实拍 Windows 桌面端首页、Edge Neural TTS 试听台、个人中心三张真实界面截图（`docs/screenshots/desktop-*.png` + 一键复现脚本 `tools/capture-screenshots.ps1`），并参考 `suira-desktop` 风格重排 README（图文交替展示，移除全部占位符）。
- 新增 `docs/` 完整文档集（`使用说明.md`、`已知问题.md`、`开发指南.md`）与根目录架构章程 `ARCHITECTURE.md`。
- 新增 `.github/workflows/ci.yml`（push / PR 自动执行 `flutter analyze` + `flutter test` + `.env` 防泄露检查）与 `.github/workflows/release.yml`（打 `v*` tag 自动校验版本、并行构建 Windows 安装包/便携 ZIP 与 Android APK、生成 `SHA256SUMS.txt` 并发布 Release）。
- 新增 Windows Inno Setup 6 简体中文/英文自动适配安装向导（`windows/installer/az_setup.iss` + 官方 `ChineseSimplified.isl`），生成固定命名安装包 `AZ-Setup-x64.exe`（简体中文系统直接显示全中文安装向导、自选安装目录、可选桌面快捷方式、开始菜单入口、完整卸载程序、AZ 应用图标与版本元数据；Windows 主窗口标题升级为「AZ 英语学习」），保留 `AZ-windows-x64.zip` 作为便携备选。
- 新增 `tools/` 自动化工程脚本套件：`build-release.ps1`、`release-package-check.ps1`、`installer-lifecycle-check.ps1`、`clean-dev-artifacts.ps1`、`capture-screenshots.ps1`。
- 适配 Windows 安装版用户可写配置路径：`.env` 与个人中心 DeepSeek Key 保存路径统一升级至 `%APPDATA%\AZ\.env`（无需向安装目录写文件，同时兼容开发目录与便携版同级 `.env`）。
- 新增 `.github/ISSUE_TEMPLATE/`（Bug 报告与功能建议表单模板及快捷引导配置）与 1280×640 GitHub Social Preview 预览图（`docs/screenshots/social-preview.png`）。

### 计划中
- **Phase 1：基础入门三件套**（字母与 48 国际音标互动卡片、词性详解与例句点读、语法章节与学习打卡），完成后补充产品截图。

---

## [v0.1.0] · 2026-12-11

首个 Windows + Android 双端预览版，完成 **Phase 0（工程底座与音频/TTS 基础设施）** 与 **Phase 0.5（个人中心与跨端数据互通底座）**。

### 新增功能

- **Windows / Android 自适应主框架**：宽屏桌面采用左侧 `NavigationRail`，移动端自动切换为底部 `NavigationBar` 与侧滑抽屉，支持浅色 / 深色 / 跟随系统主题切换。
- **Drift 双数据库分离架构**：物理隔离教学内容库（`az_content.db`）与用户学习记录库（`az_user.db`），支持幂等种子初始化与 JSON 内容包扩展导入（`importContentPackJson`），升级词库绝不覆盖学习进度。
- **首批精选预置种子数据**：内置 26 个英文字母 + 48 个国际音标（IPA）、8 大核心词性（含 be 动词）、5 个语法主题章节、10 个趣味记忆高频词、3 篇经典双语演讲（含逐句时间轴）及 3 篇英语学习方法博客。
- **全应用统一音频与缓慢听力引擎**：基于 `media_kit (libmpv)` 实现全应用 **`0.5x–2.0x` 变速不变调**、一键开启**「缓慢听力模式」**（默认 `0.70x`，可调 `0.50x–0.85x`）、单句循环以及全局常驻迷你播控条。
- **免配置 Edge Neural TTS 与本地缓存**：内置纯 Dart 微软神经语音客户端（美/英多音色），首次合成自动落盘为 `.mp3` 缓存实现离线秒播，断网时自动兜底系统语音；首页内置实时试听台。
- **DeepSeek API 本地安全接入**：封装中英互译（含句型要点与核心词提取）和 AI 英语对话客户端；API Key 仅存于本机 `.env` 或移动端本机配置，绝不上传、不导出、不同步。
- **全新「个人中心」模块（`/profile`）**：
  - 整合原「设置」入口（`/settings` 自动重定向至 `/profile`）。
  - 支持自定义预设头像、昵称、签名与每日学习目标。
  - 学习统计看板：展示连续打卡天数、累计打卡天数、学习总时长、已掌握单词数与近 7 天学习柱状图，并提供收藏与学习记录明细抽屉。
  - 支持可同步偏好设置（明暗主题、默认慢听倍速、默认音色）、本地 TTS 缓存查看与一键清理、本机软重置。
- **PC / Android 跨端数据互通（`.azbackup.json`）**：
  - 用户库升级至 Schema v2，全部可同步表采用 `sync_id` + UTC 毫秒时间戳 `updated_at` + 软删除墓碑 `deleted_at` + `device_id`。
  - 实现 `UserSyncEngine`：白名单导出带 **SHA-256 完整性校验**的 `.azbackup.json`（严格过滤 TTS 缓存与 DeepSeek API Key）；导入支持 **Dry-Run 变更预览确认**与单事务 **LWW（新者胜出）冲突合并**及软删除传播。
  - 预留 `CloudSyncTransport` 抽象接口，为后续 WebDAV / GitHub 私有仓库自动云同步奠定基础。

### 工程与发布

- 移除暂缓的 `ios/` 平台目录，聚焦 Windows 与 Android 双端体验。
- 首次发布 Windows 免安装压缩包（`AZ-windows-x64.zip`）与 Android 安装包（`AZ-android.apk`），并在 README 提供始终指向最新版的固定下载直链。

[Unreleased]: https://github.com/liquor8486/az/compare/v0.2.0...HEAD
[v0.2.0]: https://github.com/liquor8486/az/compare/v0.1.1...v0.2.0
[v0.1.1]: https://github.com/liquor8486/az/compare/v0.1.0...v0.1.1
[v0.1.0]: https://github.com/liquor8486/az/releases/tag/v0.1.0
