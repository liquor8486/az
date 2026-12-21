# PROGRESS.md — AZ 项目开发进度与关键决策记录

> **维护约定**：每完成一个 Phase（或重要里程碑），必须同步更新本文件后再执行 `git commit` 与 `git push`。

---

## 1. 当前总览

- **当前阶段**：**`v0.2.3` 正式版已验收并发布（全 App 苹果式界面改版 + 蓝底白字 AZ 新图标）** ✅
- **下一阶段**：**后续规划（真题模块 / AI 陪练与例句补充 / 学习路径 11–14 关 / WebDAV 云同步 / Android 正式签名）** ⏳
- **已发布版本**：GitHub **Public 公开仓库** `https://github.com/liquor8486/az`（MIT 开源；当前最新正式版为 [`v0.2.3`](https://github.com/liquor8486/az/releases/tag/v0.2.3) / `0.2.3+6`）
- **本机路径**：`D:\T3code\az`

| 阶段 | 模块范围 | 状态 |
| :--- | :--- | :---: |
| **Phase 0** | Windows 环境搭建、工程骨架、`.env` 安全隔离、Drift 双库与种子数据、音频变速/缓慢听力引擎、Edge Neural TTS 缓存、DeepSeek 客户端、自适应壳与 Windows 编译运行验证 | ✅ 已完成 |
| **Phase 0.5** | 可同步用户数据库（`az_user.db` v2：`syncId` / UTC `updatedAt` / 软删除 `deletedAt` / `deviceId`）、`UserSyncEngine`（`.azbackup.json` 白名单导出 + SHA-256 校验 + LWW 合并）、`CloudSyncTransport` 预留接口、整合「个人中心」模块（资料/统计/收藏记录/设置/备份互通） | ✅ 已完成 |
| **v0.1.0 发版 & 仓库规范** | 本地配置 JDK 21 + Android SDK 36 + Inno Setup 6，构建 Windows 安装包（`AZ-Setup-x64.exe`）+ 便携版（`AZ-windows-x64.zip`）+ Android（`AZ-android.apk`）+ `SHA256SUMS.txt` 四件套并发布 `v0.1.0` Release，适配 `%APPDATA%\AZ\.env` 用户可写配置，仓库公开并补齐 About/Topics、`CHANGELOG.md`、`CONTRIBUTING.md`、Issue 模板与 Social Preview | ✅ 已完成 |
| **v0.1.1 设置拆分 & 应用内更新** | 拆分独立「设置」页六大分组（外观/音频/学习/AI/数据/关于与更新）、个人中心聚焦资料/统计/收藏、`package_info_plus` 动态读取包版本（移除硬编码版本号）、应用内流式下载安装包 + 进度/取消 + `SHA256SUMS.txt` 校验 + 自动拉起安装，构建并发布 `v0.1.1` 双端正式版并修正 `v0.1.0` 说明哈希 | ✅ 已完成 |
| **改版第 1 步（导航与今日页骨架）** | 底部 5 栏导航（今日 / 学习 / 单词 / 真题 / 我的）、「今日」首屏骨架（本地真实打卡/时长/今日词数 + 拍照识词「二期开放」大按钮 + 四行今日任务）、学习/单词/真题占位页、旧博客 UI 下线（保留代码）、演讲与缓慢听力移入「学习」页并标注「精听」、完整保留个人中心/六分组设置/应用内更新/备份导入导出 | ✅ 已完成 |
| **改版第 2 步（离线核心 2000 词数据层）** | 基于开源 ECDICT (MIT) 按词频 + 四六级标记筛选核心 2000 词并随应用打包（`assets/lexicon/core_2000.json`）、升级 `az_content.db` 至 Schema v2、`CoreLexiconLoader` 独立版本升级机制（严格不触碰 `az_user.db` 用户学习进度）、新增生成/校验脚本与自动化测试 | ✅ 已完成 |
| **改版第 3 步（单词学习闭环与 FSRS）** | 修复词库释义分段去重（升级至 `2026.12.2`）、接入开源 **FSRS-4.5 官方默认 17 参数**、`az_user.db` 无损升级至 Schema v3（持久化 FSRS 状态与每日新词量，默认 20）、上线「单词」页 / 一屏一词「单词卡」（复用 Edge TTS、例句「例句待补充」占位、忘了/模糊/记得）/「生词本」、设置页新增「每日新词目标量」、今日页「新词/复习」接真实数据直达单词卡 | ✅ 已完成 |
| **改版第 4 步（学习闯关路径）** | 「学习」页升级为 5 阶段闯关路径（48 音标 → 拼读规则 → 词性 → 句子成分 → 时态），前 10 关完整可用（音标 4 关含 48 音标点读、拼读 2 关、词性 2 关、句子成分 1 关、时态 1 关；每关含讲解 + 选择/填空小练习 + 过关测验解锁下一关），第 11–14 关目录占位标注「待更新」、未解锁关卡灰显、进度持久化至 `az_user.db`、今日页「学习关卡」显示当前关卡并直达、底部保留「精听」演讲与慢听入口 | ✅ 已完成 |
| **改版第 5 步（打卡与统计、学习日历）** | 前台场景计时器（单词卡 / 学习关卡 / 精听三场景退出结算，切后台立即暂停不偷计时）、任务完成自动打卡（无手动补卡按钮）、个人中心新增「当月学习日历」（只显示当月日期与本月打卡/未打卡月度汇总，不按周拆）、今日页与个人中心数据 100% 同源一致、纳入 `.azbackup.json` 导出/导入且按日去重合并绝不算重天数 | ✅ 已完成 |
| **改版第 6 步（一期验收与 `v0.2.0` 发版）** | 完成 8 项全流程自测、更新 `README.md` 与 `CHANGELOG.md`（明确区分一期已实现与规划中功能、如实标注 Android Debug 签名）、版本升级 `0.2.0+3`、构建并发布 `v0.2.0` 正式 Release 四件套并验证三方 SHA-256 一致性与全部 `latest` 下载直链 | ✅ 已完成 |
| **`v0.2.1`（简化版拍照识词）** | 今日页接入真「拍照识词」按钮（Android 拍照/相册，Windows 选图不崩溃）+ 无 Key 跳转设置提示 + 「拍照单词合集」入口；OpenAI 视觉兼容客户端（1 主词 + 最多 3 备选 + 人话错误提示）；识别结果页（优先本地核心 2000 词库 + Edge TTS + 备选/手改 + 保存/取消）；「拍照单词」合集网格与详情页（防重复生词本状态标注、删除同步清照片）；`az_user.db` 无损升 v4（`photo_words` 表）并纳入 `.azbackup.json`（只带元数据，照片绝不进备份，无图导入显示占位图）；发布 `v0.2.1` 正式 Release 四件套 | ✅ 已完成 |
| **`v0.2.2`（全 App 墨蓝编辑风 + 真实视觉识词）** | 全应用套用墨蓝编辑风规范（浅 `#FBFAF7`/墨蓝 `#1D4E89`/金 `#C49A4A`，深 `#14161A`/`#6FA3DC`，纯文字双端导航，清零旧青绿与装饰性英文标题）；拍照识词接入火山方舟 `doubao-seed-2-1-turbo-260628`、设置页改称「AI 接口」、发送前自动压缩至 800px JPEG 并关闭多余 thinking 提速；完成真实 Key 端到端识别→保存→强杀重启→合集可见验证与全量备份/更新回归，发布 `v0.2.2` 正式 Release 四件套 | ✅ 已完成 |
| **`v0.2.3`（全 App 苹果式改版 + 蓝底白字 AZ 图标）** | 仅改界面与图标，不动业务逻辑/数据结构/拍照识词/更新与备份：全应用切换为苹果式设计系统（浅灰底 `#F5F5F7`、纯白圆角 22 轻阴影卡片、系统无衬线、苹果蓝 `#0071E3`、完成绿 `#34C759`，深色 `#000000`/`#2C2C2E`/`#F5F5F7`/`#0A84FF`），清零衬线字体、旧墨蓝、金色与暖白底；保持双端纯文字导航不动（选中变蓝加粗，无图标/角标/悬浮/毛玻璃）；Windows 侧栏底部改为连续打卡白卡，Android 今日页旁注携带连续打卡天数；应用图标暂定为蓝底白字居中 `AZ` 并替换 Windows + Android 全套尺寸；发布 `v0.2.3` 正式 Release 四件套 | ✅ 已完成 |
| **Phase 1** | 字母与国际音标、词性详解、英语语法章节（完成后补齐应用截图） | ⏳ 下一步 |
| **Phase 2** | 单词趣味记忆（释义/记忆法/技巧/例句/TTS/生词进度）、句子翻译与 AI 对话（DeepSeek） | ⬜ 待开始 |
| **Phase 3** | 著名英语演讲（原文/译文/音频逐句同步）、听力中心（缓慢听力专场/AB 复读）、学习博客阅读 | ⬜ 待开始 |
| **Phase 4** | 第二步云端自动同步（WebDAV 首选 / GitHub 私有仓库备选）、首页学习看板、Windows 快捷键、GitHub Actions 自动化双端 CI 打包发版与正式 Android 签名 | ⬜ 待开始 |

---

## 2. 已完成的 Phase 详情

### Phase 0：工程底座与公共基础设施（完成日期：2026-12-10）

1. **Windows 开发环境就绪**
   - 安装 Flutter `3.50.2`（Dart `3.14.2`）至 `C:\src\flutter` 并加入 `PATH`，配置官方国内镜像（`pub.flutter-io.cn` / `storage.flutter-io.cn`）。
   - 安装 Visual Studio 2022 Community（含「使用 C++ 的桌面开发」工作负载）与 `C:\src\tools\nuget.exe`，开启 Windows 开发者模式。
   - `flutter doctor` 中 Flutter、Windows Version、Visual Studio、Windows Desktop Device 全部 `[√]`。（Android Studio 可在需要打 Android APK 时再安装。）
2. **安全配置与开源准备**
   - 建立 `.env.example` 与本地 `.env`，`.gitignore` 严格排除 `.env`、构建产物、TTS 缓存与 `.db` 文件，全仓扫描 0 密钥泄露。
   - 添加 `MIT LICENSE`、精美 `README.md`（含截图占位 `docs/screenshots/`）以及 `AGENTS.md` / `PROGRESS.md` 交接文档。
3. **Drift 双数据库 + 精选种子数据**
   - `az_content.db`（教学内容库）与 `az_user.db`（用户学习记录库）物理隔离，支持幂等初始化与 `importContentPackJson(...)` 扩展导入。
   - 已内置首批精选种子数据并验证入库：**26 字母 + 48 国际音标、8 大核心词性（含 be 动词）、5 个语法主题章节、10 个趣味记忆单词、3 篇经典双语演讲（含时间轴分段）、3 篇英语学习方法博客**。
4. **音频引擎 + Edge Neural TTS + DeepSeek 客户端**
   - `AzAudioController`（`media_kit`）：统一支持 **0.5x–2.0x 变速不变调**、一键**缓慢听力模式**（默认 `0.70x`，可调 `0.50x–0.85x`）、单句循环。
   - `EdgeTtsClient` + `AzTtsService`：纯 Dart 实现免配置 Microsoft Edge Neural TTS（美/英多音色），本地 `.mp3` 缓存落盘并索引至 `az_user.db`，离线兜底系统 `flutter_tts`。
   - `DeepSeekService`：已封装中英互译（含句型解析/核心词）与 AI 英语对话接口。
5. **自适应 UI 框架与验证**
   - PC 宽屏左侧 `NavigationRail` + 移动端底部 `NavigationBar`/抽屉 + 全局常驻 `GlobalMiniPlayer` 与 `SpeedControlSheet`。
   - 首页内置种子数据概览与 Edge Neural TTS + 缓慢听力实时试听台；设置页支持明暗主题、默认慢听倍速、TTS 缓存清理与本地 Key 配置。
   - **验证通过**：`flutter analyze` 0 issues；`flutter test` 5/5 全部通过；`flutter build windows --debug` 编译出 `az.exe` 并已启动桌面窗口验收。

### Phase 0.5：个人中心与 PC / Android 可同步数据底座（完成日期：2026-12-11）

1. **彻底移除 `ios/` 目录**：清理全部 40 个 iOS 模板文件，仓库聚焦 Windows + Android 双端。
2. **`az_user.db` 升级至 Schema v2（面向同步的永久表结构）**
   - 新增 `user_profiles`（个人资料 + 可同步偏好设置）与 `local_sync_meta`（本机设备 ID 与导出/导入时间，绝不同步）。
   - 5 张可同步用户表（`user_profiles`, `user_word_progress`, `sentences`, `user_learning_logs`, `user_progress_states`）全部统一采用 `sync_id`（UUID v4 或确定性自然键，如单词用小写 `word_key`）+ UTC `updated_at` 毫秒时间戳 + 软删除 `deleted_at` + `device_id`。
   - 保持 `audio_cache_entries` 与 `DeepSeek API Key`（仅存本机 `.env` / `SharedPreferences`）严格隔离，代码层白名单确保绝不进入备份文件。
3. **跨端导出/导入合并引擎与云同步预留接口**
   - 实现 `UserSyncEngine`（`lib/core/sync/user_sync_engine.dart`）：导出带 `checksum_sha256` 完整性校验的 `.azbackup.json`；导入支持 Dry-Run 预览与单事务 LWW（新者胜出）+ 软删除墓碑传播。
   - 预留 `CloudSyncTransport` 抽象接口（`lib/core/sync/cloud_sync_transport.dart`），供第二步无缝接入 WebDAV（首选）或 GitHub 私有仓库（备选）。
4. **「个人中心」模块落地并整合原「设置」入口**
   - 路由升级为 `/profile`（`/settings` 自动重定向至 `/profile`），导航精简清爽。
   - 完整实现：预设头像/昵称/签名/每日学习目标编辑、学习统计看板（连续打卡、累计打卡、学习总时长、已掌握单词、近 7 天柱状图）、收藏与学习记录明细抽屉、可同步偏好设置、本机私密 DeepSeek 配置区、一键导出与带预览确认的智能导入合并、TTS 缓存清理与软重置。
5. **验证通过**
   - `flutter analyze`：0 issues
   - `flutter test`：**10/10 全部通过**（覆盖 LWW 冲突裁决、软删除传播、SHA-256 篡改拦截、API Key 零泄露断言、学习打卡与时长统计聚合）
   - `flutter build windows --debug`：Windows 桌面版编译通过（`az.exe`）

### v0.1.0 首发预览版与仓库成熟度建设（完成日期：2026-12-11）

1. **Android 构建工具链就绪**
   - 安装轻量级 Temurin JDK 21 至 `C:\src\jdk-21`、Android Command-Line Tools 与 Android SDK 36 至 `C:\src\android-sdk` 并完成 `flutter config` 配置；`flutter doctor` 中 Flutter、Windows、Visual Studio、Android toolchain 全部 `[√]`。
   - 在用户级 `~/.gradle/gradle.properties` 配置 `kotlin.incremental=false`，规避 Windows 跨盘符（`C:` Pub 缓存与 `D:` 工程目录）Kotlin 增量编译缓存锁问题。
2. **Windows 简体中文安装包、自动化门禁与四件套发版**
   - 安装 Inno Setup 6，引入官方简体中文语言包（`windows/installer/languages/ChineseSimplified.isl`）并编写全中文/英文自动适配脚本 `windows/installer/az_setup.iss`；替换默认 Flutter 图标为多分辨率 AZ 图标（`windows/runner/resources/app_icon.ico`），完善 `Runner.rc` 版本元数据并将主窗口标题升级为「AZ 英语学习」。
   - 适配 Windows 用户可写配置目录：`EnvConfig` 与个人中心 DeepSeek Key 保存/清理逻辑统一指向 `%APPDATA%\AZ\.env`（不再要求写入安装目录，兼容开发/便携版 `.env`），新增对应单元测试并通过（11/11）。
   - 参考 `suira-desktop` 沉淀 `tools/` 工程自动化套件：`build-release.ps1`（一键构建）、`release-package-check.ps1`（产物安全/哈希/依赖门禁）、`installer-lifecycle-check.ps1`（中文与空格路径安装/桌面启动/覆盖升级/0 残留卸载实测）、`clean-dev-artifacts.ps1`（安全清理），并将“开工前四问”、单文件体量上限与 UI 可访问性底线写入 `AGENTS.md`。
   - 确立每次 Release 上传 **4 个固定命名附件**的发版标准：`AZ-Setup-x64.exe`（首选简体中文安装包）+ `AZ-windows-x64.zip`（便携备选）+ `AZ-android.apk` + `SHA256SUMS.txt`（全部留在本地 `releases/`，已 `.gitignore`）。
   - 更新 `README.md` 下载区为首选安装包 `AZ-Setup-x64.exe` + 便携版 `AZ-windows-x64.zip` + `AZ-android.apk`，并补充未签名安装包 SmartScreen 提示说明与 `%APPDATA%\AZ\.env` 配置指引。
   - 跑通 `release-package-check.ps1` 与 `installer-lifecycle-check.ps1` 全部门禁，并同步更新 [`v0.1.0`](https://github.com/liquor8486/az/releases/tag/v0.1.0) Release 附件且验证全部固定直链 `302 -> 200 OK`。
3. **仓库成熟度配件、真实截图、文档体系与自动化 CI/CD 补齐**
   - 仓库已切换为 **Public**，通过 `gh repo edit` 设置 About 一句话介绍与 5 个 Topics（`flutter`, `english-learning`, `language-learning`, `android`, `windows`）。
   - 补齐应用内检查更新（`lib/core/update/app_update_service.dart` + `UpdateCheckCard` + 导航角标），`pubspec.yaml` 版本对齐 `0.1.0+1`，新增 4 项单元测试（全仓 `flutter test` **15/15 通过**，`flutter analyze` 0 issues）。
   - 新增自动化截图脚本 `tools/capture-screenshots.ps1`，实拍 Windows 桌面端 3 张真实界面图（`desktop-home.png`、`desktop-tts-studio.png`、`desktop-profile.png`），参考 `suira-desktop` 风格重排 `README.md`（图文交替展示，彻底移除占位符）。
   - **旗舰级 Editorial Acoustic Studio 深度重构与全模块交互落地（2026-12-13）**：
     - 构建三层建筑光学设计系统（外框 `#F0F2F5` / `#0D0F12` 与 Win11 原生标题栏零接缝融合 → 内嵌圆角工作台画布 → 1px 精密切割悬浮面板）与全套自研桌面触感控件（`az_kit.dart`、60fps 声学频谱组件 `az_waveform.dart`、零依赖表格/代码精排 `az_markdown_lite.dart`）。
     - 彻底移除 `ModulePlaceholderPage` 空白占位页，基于 `az_content.db` 与 `az_user.db` v2 完整打通 9 个顶层路由的真实交互体验（今日工作台、74 字母与国际音标口型工坊、八大词性、两级语法树、DeepSeek 双语精译与 AI 陪练、逐句时间轴双语演讲厅、三步变速缓慢听力靶场、精读专栏，以及拆分为 4 个高内聚子组件的模块化个人中心；独立「趣味词库工作坊」`vocabulary_page.dart` 按最新需求暂缓停止制作并下线，底层词表与同步进度表保留以备后续独立规划）。
     - `flutter analyze` 0 issues，`flutter test` **18/18 全部通过**，重新实拍并审校桌面浅色/深色/个人中心高清截图，重新打包双端 Release 四件套并通过全部自动化门禁。
   - 新增完整文档体系：[`ARCHITECTURE.md`](ARCHITECTURE.md)、[`docs/使用说明.md`](docs/使用说明.md)、[`docs/已知问题.md`](docs/已知问题.md)、[`docs/开发指南.md`](docs/开发指南.md)、[`CHANGELOG.md`](CHANGELOG.md)、[`CONTRIBUTING.md`](CONTRIBUTING.md) 及 `.github/ISSUE_TEMPLATE/`、Social Preview 预览图（`docs/screenshots/social-preview.png`）。
   - 新增 GitHub Actions 流水线：`.github/workflows/ci.yml`（push/PR 自动 analyze + test + `.env` 防泄露）与 `.github/workflows/release.yml`（`v*` tag 自动构建 Windows 安装包/便携 ZIP + Android APK + `SHA256SUMS.txt` 并发布 Release）。

---

### AZ 改版第 1 步：五栏底部导航与「今日」页骨架（完成日期：2026-12-19，已确认并提交 `2c5a023`）

1. **五栏底部导航壳层与路由重构**（`lib/app/shell/az_adaptive_shell.dart`、`lib/app/router.dart`、`lib/main.dart`）
   - 应用导航统一切换为底部 5 栏：**今日（`/today`）/ 学习（`/learn`）/ 单词（`/words`）/ 真题（`/exams`）/ 我的（`/profile`）**，打开 App 默认进入「今日」页。
   - 二级页面（`/speeches`、`/listening`、`/settings` 等）自动提供顶部返回栏；全局音频迷你条仅在播放或进入精听/听力页时浮现，保持五栏主界面安静留白。
   - 旧博客入口从 UI 彻底下线（`/blog` 重定向至 `/learn`，`lib/features/listening/presentation/blog_page.dart` 代码完整保留在仓库中）。
2. **「今日」页骨架与本地真实数据**（`lib/features/today/presentation/today_page.dart`、`lib/data/db/user_db.dart`）
   - 在 `UserLearningStats` 补齐 `todayWordCount` 真实统计（不改表结构，查询本地 `user_word_progress` 与 `user_learning_logs` 当日词汇数，无数据时严格为 `0`）。
   - 顶部展示「连续打卡 / 今日学习时长 / 今日单词数」安静数据条；中部放置全宽「拍照识词」大按钮（点击提示「二期开放」，不做拍照识别功能）；底部为「今日任务」四行入口（新词、复习、学习关卡、听力）。
   - 遵循单焦点、大字号、多留白设计，去除装饰性英文小标题与堆叠徽章。
3. **占位页与既有核心能力保留**（`lib/features/placeholders/tab_placeholder_pages.dart`）
   - 「单词」「真题」为极简占位页（标题 + 一句说明）；「学习」页在标题与说明下方放置「精听」分区，保留「著名英语演讲 · 精听（`/speeches`）」与「缓慢听力训练 · 精听（`/listening`）」入口。
   - 「我的」页直接复用既有 `ProfilePage` 及六分组 `SettingsPage`，精听、个人中心、应用内更新（含 GitHub API 403 限流时自动降级 `/releases/latest` 重定向检查）与 `.azbackup.json` 备份导入导出均完整保留。
4. **验收结果**
   - `flutter analyze`：**0 issues**。
   - `flutter test`：**24/24 全部通过**（新增 `test/today_and_navigation_test.dart`，同时覆盖应用内更新检查/校验与备份导入导出测试）。
   - Windows 桌面端（`build\windows\x64\runner\Release\az.exe`，`0.1.1+2`）实机运行并通过「今日」页、「学习」页、「设置 → 关于与更新」截图验收，确认 1280×720 无裁切、五栏切换正常、实测联网更新检查返回 `v0.1.1 已是最新版`。

---

### AZ 改版第 2 步：ECDICT 离线核心 2000 词库数据层（完成日期：2026-12-19，已确认并提交 `fc1afd9`）

1. **开源词典 ECDICT 筛选与随包离线词库**（`tools/build_ecdict_lexicon.dart`、`assets/lexicon/core_2000.json`、`assets/lexicon/ECDICT-LICENSE.txt`）
   - 以开源 **ECDICT**（MIT License，共 770,612 行）为底座，按 **现代语料词频 `frq` + BNC 词频 + 四六级标记（`cet4` / `cet6`）** 从 5,700 个完整候选词中筛出核心 **2,000 词**（`CET4=235`、`CET4/CET6=1660`、`CET6=105`），并修正西里尔 `ә` 为标准国际音标 `ə`、清理学科重复标签。
   - 每词包含完整字段：`word`（单词）、`phonetic`（音标）、`part_of_speech`（词性）、`meaning_zh`（中文释义）、`frequency_rank`（词频排名 1..2000）、`exam_tags`（四六级标记）；`example_en`、`example_zh`、`memory_tip` 按要求留空待第 3 步补充。
   - 词库内置版本号 `lexicon_version: "2026.12.1"` 并随应用打包（`pubspec.yaml` 注册 `assets/lexicon/`），完全离线可用、零联网拉词。
2. **双库隔离与词库版本升级不丢进度**（`lib/data/db/tables/content_tables.dart`、`lib/data/db/content_db.dart`、`lib/data/lexicon/core_lexicon_loader.dart`、`lib/data/seed/seed_data_loader.dart`、`lib/data/db/database_providers.dart`）
   - `ContentDatabase`（`az_content.db`）升级至 **Schema v2**（平滑 `onUpgrade` 加列），新增 `phonetic`、`partOfSpeech`、`examTags`、`exampleEn`、`exampleZh`、`lexiconVersion` 字段及分页/查词查询接口。
   - 新增 `CoreLexiconLoader`：通过 `content_meta.lexicon_version` 独立管控词库版本，升级词库时仅原子刷新 `az_content.db` 的 `words` 表，**绝不触碰独立存储在 `az_user.db` 的 `user_word_progress`（按小写 `wordKey` 关联）**，确保用户已学/复习/收藏/笔记进度 100% 保留。
   - 本步严格仅做数据层，未改动背词界面。
3. **校验脚本、自动化测试与体积增量验收**（`tools/validate_lexicon.dart`、`test/core_lexicon_test.dart`）
   - `dart run tools/validate_lexicon.dart --sample=10`：**PASS**（词条数 = `2000`、重复词 = `0`、空音标 = `0`、空释义 = `0`、空词性 = `0`、空四六级标记 = `0`、例句/记忆法非空 = `0`）。
   - `flutter analyze`：**0 issues**；`flutter test`：**27/27 全部通过**（含词库完整性断言、离线幂等加载、以及 v1 → v2 升级保留全部 `user_word_progress` 实测）。
   - **应用体积增量**（Windows Release 实测对比）：
     - 未压缩桌面构建目录：`49,317,269 B` → `49,789,708 B`，**增量 `+472,439 B`（`+461.37 KB` / `+0.45 MB`，约 `+0.96%`）**；
     - `flutter_assets` 目录：`611,981 B` → `1,084,420 B`（其中 `core_2000.json` 占 `471,222 B` / `460.18 KB`，`ECDICT-LICENSE.txt` 占 `1,063 B`）。

---

### AZ 改版第 3 步：单词学习闭环、FSRS 复习排期与生词本（完成日期：2026-12-19，已确认并提交 `69d07c3`）

1. **词库释义分段去重修复**（`tools/build_ecdict_lexicon.dart`、`tools/validate_lexicon.dart`、`assets/lexicon/core_2000.json`）
   - 合并 `vt.` / `vi.` 为统一 `v.`，并对词条内跨词性与同词性释义分段全局去重（如 `claim` 清洗为 `n. 要求，要求权，断言，权利；v. 认领，主张，提出要求`）。
   - 词库版本升级至 `2026.12.2`（`456.51 KB`），`validate_lexicon.dart` 新增「释义重复词条 == 0」断言且全部 **PASS**。
2. **FSRS-4.5 官方默认参数算法与 `az_user.db` Schema v3 无损升级**（`lib/core/srs/fsrs.dart`、`lib/data/db/tables/user_tables.dart`、`lib/data/db/user_db.dart`、`lib/core/sync/user_sync_engine.dart`）
   - 直接采用开源 **FSRS-4.5** 官方默认 17 权重参数与 `requestRetention = 0.9`（未手工调参），映射三态评价「忘了 / 模糊 / 记得」并实时预览下次复习时间。
   - `UserDatabase` 无损升级至 Schema v3：`user_profiles` 新增 `daily_new_word_goal`（默认 `20`），`user_word_progress` 新增 `first_learned_at` 与 `fsrs_*` 完整状态列；同步接入 `UserSyncEngine`（`.azbackup.json` 跨端互通兼容旧版备份）。
3. **单词学习全闭环界面与今日页联动**（`lib/features/words/`、`lib/features/today/presentation/today_page.dart`、`lib/features/settings/presentation/widgets/appearance_audio_learning_sections.dart`、`lib/app/router.dart`、`lib/app/shell/az_adaptive_shell.dart`）
   - **「单词」页（`/words`）**：展示今日新词、待复习、已掌握指标，点击「开始学习」直达单词卡，提供「生词本 / 新词专场 / 到期复习」入口。
   - **「单词卡」（`/words/study`）**：一屏一词，大字单词、音标、复用既有 Edge Neural TTS 发音按钮、词性、去重中文释义；例句区严格显示「例句待补充」占位（绝不 AI 现场编例句）；右上角一键「加入/移出生词本」，底部「忘了 / 模糊 / 记得」三按钮按 FSRS 排期落盘并支持桌面快捷键（`1/2/3/Space/S`）。
   - **「生词本」（`/words/notebook`）**：展示已收藏单词、音标、释义与 FSRS 下次复习时间，支持一键移出与点击直达卡片复习。
   - **「我的 → 设置 → 学习」**：新增「每日新词目标量」滑块与快捷档位（默认 `20` 词）。
   - **「今日」页**：任务列表「新词」「复习」两行接入本地真实数据，点击直达对应模式单词卡。
4. **验收结果**
   - `dart run tools/validate_lexicon.dart`：**PASS**（2000 词、0 重复词、0 释义重复、0 空音标/释义）。
   - `flutter analyze`：**0 issues**；`flutter test`：**31/31 全部通过**（新增 [test/fsrs_and_word_study_test.dart](test/fsrs_and_word_study_test.dart) 覆盖 FSRS 官方参数、真实磁盘 SQLite 重启持久化与三页面组件测试）。
   - **Windows 实机强杀重启持久化实测**：实机 `az.exe`（`PID 14300`）点击学完 5 个词（`state` 忘了+收藏、`might` 模糊+收藏、`part` / `against` / `system` 记得）后强杀进程，校验落盘 `az_user.db` 5 条 FSRS 记录完整无损；重启 `az.exe` 后截取完整无裁切的「单词页（已学 5/20、剩 15、生词本 2 词）」「单词卡」「生词本（含 FSRS 排期）」三张截图验收通过。

---

### AZ 改版第 4 步：「学习」板块闯关路径（完成日期：2026-12-19，已确认并提交 `5afb504`）

1. **5 阶段闯关路径与前 10 关完整课程内容**（`lib/features/learn/models/learn_level.dart`、`lib/features/learn/data/phonetics_levels_data.dart`、`lib/features/learn/data/core_rules_levels_data.dart`、`lib/features/learn/data/learning_path_catalog.dart`）
   - 严格按顺序组织：**48 国际音标（第 1–4 关，完整覆盖 12 单元音 + 8 双元音 + 16 成对清浊辅音 + 12 其余辅音 = 48 音标）→ 拼读规则（第 5–6 关）→ 核心词性（第 7–8 关）→ 句子成分（第 9 关）→ 核心时态前段（第 10 关）**；第 11–14 关列目录占位并标注「待更新」。
   - 所有讲解语言简洁直白、不堆术语；音标关每个音标卡片均可一键点读发音（复用现有 Edge Neural TTS）。
   - 每关均内置三段闭环：**讲解 → 小练习（选择 + 填空，即时判题解析）→ 过关测验（答对 2/3 以上即过关并解锁下一关）**。
2. **闯关总览、解锁持久化与今日页/精听联动**（`lib/features/learn/providers/learn_path_providers.dart`、`lib/features/learn/presentation/learn_path_page.dart`、`lib/features/learn/presentation/learn_level_page.dart`、`lib/features/learn/presentation/widgets/learn_question_runner.dart`、`lib/features/today/presentation/today_page.dart`、`lib/app/router.dart`、`lib/app/shell/az_adaptive_shell.dart`）
   - 闯关完成状态写入 `az_user.db` 的 `user_progress_states`（`module_type = 'learn_level'`）及 `user_learning_logs`（零改表，原生兼容 `.azbackup.json` 跨端备份），未解锁关卡灰显锁定。
   - 「今日」页「学习关卡」行实时显示当前进度（如 `当前：第 2 关 · 8 个双元音`），点击直达对应关卡。
   - 「学习」页底部完整保留「精听」分区（`著名英语演讲 · 精听` 与 `缓慢听力训练 · 精听`，原样接回）。
3. **验收结果**
   - `flutter analyze`：**0 issues**；`flutter test`：**34/34 全部通过**（新增 `test/learn_path_test.dart` 覆盖 48 音标完整性、10 关结构、磁盘 SQLite 重启持久化及组件交互）。
   - **Windows 实机过关强杀重启实测**：在 `az.exe`（`PID 46052`）完成第 1 关过关测验并强杀进程，校验 `az_user.db` 已写入 `learn_level:level-01-monophthongs (is_completed=1)`；重启后路径总览准确显示「已通关 1 / 10 关」「第 1 关 已通关」「第 2 关 当前关卡」，今日页同步更新为「当前：第 2 关 · 8 个双元音」，所有要求截图完整无裁切验收通过。

---

### AZ 改版第 5 步：打卡与统计、前台计时结算与当月学习日历（完成日期：2026-12-19，已确认并提交 `f6b6776`）

1. **前台场景计时与退出结算**（`lib/core/study/study_session_timer.dart`、`lib/data/db/database_providers.dart`、`lib/features/words/presentation/word_study_page.dart`、`lib/features/learn/presentation/learn_level_page.dart`、`lib/features/listening/presentation/speeches_page.dart`、`lib/features/listening/presentation/listening_center_page.dart`）
   - 新增 `ForegroundStudyTimer`（基于 `WidgetsBindingObserver`）：仅在应用处于 `AppLifecycleState.resumed` 前台时计时，切后台/失焦立即暂停，严禁后台偷偷计时；退出单词卡、学习关卡、精听（演讲/慢听）三场景时一次性结算真实有效秒数至 `user_learning_logs`（`action = 'study_time'`）。
   - 移除单次作答/点击上的固定假时长，彻底避免重复累计。
2. **自动打卡、同源统计与当月学习日历**（`lib/data/db/user_db.dart`、`lib/features/profile/presentation/widgets/monthly_checkin_calendar.dart`、`lib/features/profile/presentation/widgets/profile_identity_stats_card.dart`、`lib/features/today/presentation/today_page.dart`）
   - 当天完成任意一项今日任务（学新词 / 复习 / 过一关 / 精听一篇）即按本地自然日 `YYYY-MM-DD` 自动去重打卡，不设手动补卡按钮。
   - 「我的」页新增 `MonthlyCheckInCalendar`：仅展示当月 1..月末日期、月度汇总「本月已打卡 X 天 · 未打卡 Y 天」（不按周拆）；顶部统计卡与「今日」页全部读取同一 `userLearningStatsProvider`，保证连续打卡天数、累计单词数、累计时长与今日时长 100% 同源一致。
   - 「今日」页四行任务全部接真（新词、复习、学习关卡、听力）。
3. **备份导出/导入不丢不重与验收结果**（`test/checkin_and_stats_test.dart`）
   - 打卡与学习时长流水依托 `user_learning_logs`（UUID `syncId`）与 `user_word_progress`（小写 `wordKey`）完整纳入既有 `.azbackup.json` 导出/导入；统计端按本地日期集合去重，重导入同端或合并多端同日记录均不会丢数据、也不会把打卡天数算重。
   - `flutter analyze`：**0 issues**；`flutter test`：**37/37 全部通过**（含前台暂停/恢复计时断言、跨端同日备份合并去重断言、当月学习日历组件测试）。
   - Windows 实机验收通过：实机退出单词卡结算真实 9 秒 `study_time` 日志，「今日」页与「我的」页同源显示 `连续打卡 3 天 / 今日时长 4 分钟 / 累计单词 5 词 / 累计时长 16 分钟 / 本月已打卡 4 天 · 未打卡 15 天`，两张完整无裁切截图验收通过。

---

### AZ 改版第 6 步：一期收尾验收与 `v0.2.0` 正式发版（完成日期：2026-12-19）

1. **8 项全流程自测全部通过**：今日任务、学新词、复习排期（FSRS-4.5 + 重启持久化）、学习关卡过关（48 音标点读 + 解锁持久化）、精听（演讲 + 缓慢听力变速不变调）、打卡日历（同源统计 + 月度视图）、备份导出导入（同端重导入与双端同日合并不丢不重）、应用内检查更新（实测 `v0.2.0+3`）。
2. **文档与版本收口**：
   - 更新 `README.md` 为全新五栏架构与一期真实能力说明（明确标注拍照识词、真题、AI 陪练与例句、第 11–14 关、云同步为规划中，并如实注明 Android APK 为 Debug 调试签名），替换 `docs/screenshots/` 为 `v0.2.0` 实拍截图。
   - 更新 `CHANGELOG.md`，版本升至 `0.2.0+3`（`pubspec.yaml`、`windows/installer/az_setup.iss`、`lib/core/sync/user_sync_engine.dart`）。
3. **构建门禁与正式发版**：
   - `flutter analyze`：**0 issues**；`flutter test`：**37/37 全部通过**；`tools/validate_lexicon.dart`：**PASS**；`tools/release-package-check.ps1 -ExpectedVersion 0.2.0`：**ALL RELEASE PACKAGE CHECKS PASSED**。
   - 发布 GitHub 正式 Release [`v0.2.0`](https://github.com/liquor8486/az/releases/tag/v0.2.0)（非预发布，Latest），上传 `AZ-Setup-x64.exe`（16.91 MB）、`AZ-windows-x64.zip`（20.49 MB）、`AZ-android.apk`（79.93 MB，Debug 签名 `CN=Android Debug`）与 `SHA256SUMS.txt` 四件套，并验证三方 SHA-256 一致与 4 条 `latest` 下载直链全部 `200 OK`。

### `v0.2.1`：简化版拍照识词（拍照/选图 + 识别 + 合集记录）（完成日期：2026-12-19）

1. **核心功能落地**：
   - **今日页真入口与无 Key 引导**：今日页「拍照识词」按钮接入真功能（Android 支持拍照与相册选图并声明 `CAMERA` 权限，Windows 无摄像头仅展示本地选图不崩溃）；未配置 AI Key 时弹窗提示并一键跳转「我的 → 设置」；按钮下方新增一行「拍照单词合集」入口。
   - **AI 视觉识词服务**（`lib/core/ai/photo_word_vision_service.dart`）：复用本机配置的 OpenAI 兼容 Key / Base URL / Model，仅识别图中主要物体 1 个主词 + 最多 3 个备选词（JSON），失败按网络/无效 Key/模型不支持视觉/未识别分类给出中文提示，绝不白屏。
   - **结果页、合集页与详情页**（`lib/features/photo_words/`）：结果页优先查询本地核心 2000 词库补全音标与释义（查不到回退 AI 释义），复用 Edge TTS 发音，支持切换备选词、手动改词与保存/取消；合集页网格展示缩略图 + 单词 + 日期；详情页展示大图、单词、音标、释义、发音、防重复状态标注（「已在生词本」/「已学」）、加入生词本与删除记录。
   - **本地存储与元数据备份**：照片文件保存至 `<ApplicationSupport>/az_photos/`；`az_user.db` 无损升级至 Schema v4 新增 `photo_words` 表；`.azbackup.json` 导出/合并仅包含单词、音标、释义与时间等元数据（**绝不包含照片本体与本地文件名**），跨端无原图导入后在合集与详情页显示占位图并标注「备份导入 · 无原图」。
2. **质量与发版验证**：
   - `flutter analyze`：**0 issues**；`flutter test`：**41/41 全部通过**（含新增 `test/photo_words_test.dart` 覆盖 JSON 解析、错误分类、无 Key 弹窗、本地存储、无照片备份序列化、跨端无图导入合并与详情防重复状态）。
   - 桌面端实机完整验收（4 张 1280×720 完整截图 + 选图识别保存后强杀 `az.exe` 重开持久性实证）。
   - 版本升至 `0.2.1+4`，构建并发布 `v0.2.1` 正式 Release 四件套（如实标注 Android Debug 签名），校验三方 SHA-256 与 4 条 `latest` 下载直链全部 `200 OK`。

### `v0.2.3`：全 App 苹果式界面改版与蓝底白字 AZ 新图标（完成日期：2026-12-21）

1. **苹果式设计系统全量落地（仅改界面，零业务逻辑/数据结构变动）**：
   - **浅色规范**：浅灰底 `#F5F5F7`，纯白卡片 `#FFFFFF`（圆角 `22`，黑 `5%` 透明、模糊 `12`、偏移 `y=2` 轻阴影），主文字 `#1D1D1F`、次文字 `#6E6E73`、弱文字 `#86868B`、分隔线 `#F0F0F3`，主色苹果蓝 `#0071E3`、完成绿 `#34C759`、6px 圆角进度条（`#E8E8ED` 底）。
   - **深色同步**：纯黑底 `#000000`（次底 `#1C1C1E`）、卡片 `#2C2C2E`、文字 `#F5F5F7`、主色提亮 `#0A84FF`、完成绿 `#30D158`，Windows 11 原生标题栏（`flutter_window.cpp`）同步适配 `#F5F5F7` / `#000000`。
   - **清零旧规范**：全仓彻底移除 Georgia/衬线字体、墨蓝 `#1D4E89`、金色 `#C49A4A`、暖白底 `#FBFAF7`、英文装饰小标题、堆叠徽章与彩色卡片底。
   - **导航纯文字不动**：Android 底部五栏导航（今日/学习/单词/真题/我的）与 Windows 左侧栏（含拍照合集）继续保持纯文字形态，选中变蓝加粗，无图标、角标、悬浮或毛玻璃；Windows 侧栏底部采用连续打卡白卡（大数字天数 + 累计词数/分钟），Android 今日页主按钮旁注内附带连续打卡天数。
   - **今日页与全页面统一**：顶部日期小灰字 + `32–34px` 粗黑大标题；今日一词白卡（`今日一词 · 核心 2000`、`46–54px` 无衬线粗黑词头、音标释义灰字、例句有则显示、苹果蓝胶囊「开始今日学习」+ 旁注 + 6px 进度条）；任务白卡（复习/学习关卡/拍照识词/精听四行，`#F0F0F3` 细线分隔，灰字状态 + `›`，完成态显示绿字）；学习、单词、单词卡、生词本、真题、拍照合集/结果/详情、我的、学习日历、设置与精听全面统一苹果式白卡分组。
2. **新应用图标（暂定蓝底白字 AZ）**：
   - 新增 [`tools/generate-icons.ps1`](tools/generate-icons.ps1)，生成 `#0071E3` 同色系圆角方块 + 居中白色粗体 `AZ` 全套尺寸：Windows 多分辨率 `app_icon.ico`（16/24/32/48/64/128/256px）及 Android `mipmap-mdpi/hdpi/xhdpi/xxhdpi/xxxhdpi` 传统圆角图标与 `mipmap-anydpi-v26` 自适应前景/背景，并同步更新 `assets/icon.svg`。
3. **验证与发版**：
   - `flutter analyze`：**0 issues**；`flutter test`：**43/43 全部通过**（覆盖拍照识词、打卡日历、备份恢复 LWW/SHA-256 与应用内检查更新回归）。
   - `tools/release-package-check.ps1 -ExpectedVersion 0.2.3` 与 `tools/installer-lifecycle-check.ps1 -ExpectedVersion 0.2.3` 全部 **PASS**。
   - 完成 Windows（1280×720）与 Android 窄屏视口（412×892）各四页（今日/单词/学习/我的）、深色模式今日页、实机联网检查更新页及桌面/启动器图标效果截图自查；版本升至 `0.2.3+6` 并发布 GitHub 正式 Release 四件套（如实标注 Android Debug 签名）。

---

## 3. 已做出的关键架构与产品决策

| 决策项 | 最终方案 | 原因与约束 |
| :--- | :--- | :--- |
| **目标平台** | **Windows (PC) + Android 双端（已移除 `ios/`）** | 聚焦 Windows 桌面端与 Android 手机端打磨体验，降低初期多端打包与签名维护成本 |
| **PC / Android 数据互通** | **两步走：第一步 `.azbackup.json` 文件导入导出（LWW + 软删除）；第二步 `CloudSyncTransport` 云同步（WebDAV 首选，GitHub 私有仓库备选）** | 数据层从 v2 起统一 `sync_id` + UTC `updated_at` + `deleted_at`，第二步零改表直接复用 `UserSyncEngine`；DeepSeek Key 仅留本机绝不导出不同步 |
| **导航结构** | **导航纯文字不动（Android 底部 5 栏纯文字 / Windows 左侧栏纯文字含拍照合集，选中苹果蓝加粗，不加图标/角标/悬浮/毛玻璃）** | 保持克制简洁与极高信息信噪比；Windows 侧栏底部配连续打卡白卡，Android 在今日页主按钮旁注带连续打卡天数 |
| **视觉风格规范（v0.2.3 起）** | **苹果式极简风格（浅灰底 `#F5F5F7` / 纯白圆角 22 轻阴影卡 / 系统无衬线 / 苹果蓝 `#0071E3` / 完成绿 `#34C759`；深色 `#000000` / `#2C2C2E` / `#F5F5F7` / `#0A84FF`）** | 彻底告别旧墨蓝 `#1D4E89`、金色 `#C49A4A`、暖白底 `#FBFAF7` 与衬线字体，统一浅/深双模式观感 |
| **应用图标方案（v0.2.3 暂定）** | **暂定蓝底（`#0071E3` 同色系）圆角方块 + 居中白色粗体 `AZ`** | 辨识度高且与苹果蓝主色一致；通过 `tools/generate-icons.ps1` 一键输出 Windows 多尺寸 `.ico` 与 Android 全套密度/Adaptive Icon |
| **跨平台框架** | **Flutter (Dart)** | 一套代码稳定覆盖 Windows / Android，桌面端与移动端 UI 一致性及生态远优于 RN-Windows |
| **本地数据库** | **Drift (SQLite3) 双库分离** | `az_content.db` 与 `az_user.db` 分离，升级词库或导入内容包绝不覆盖用户学习记录；三端原生一致 |
| **音频变速引擎** | **media_kit (libmpv)** | 原生统一支持 Windows / Android / iOS 的 `0.5x–2.0x` 变速不变调与精准进度定位 |
| **真人感读音** | **免配置 Edge Neural TTS + 本地缓存 + 系统 TTS 兜底** | 无需额外付费 Key 即可获得真人感美/英音；缓存 `.mp3` 复用且统一走 `media_kit` 实现倍速/慢听 |
| **翻译与 AI 对话** | **DeepSeek API（本地 `.env`）** | 用户已有 Key；仅存本地 `.env` 或移动端设备本地设置，绝不写死入代码、绝不提交 GitHub（注：若使用第三方 OpenAI 兼容平台如火山方舟，可在 `.env` 或设置页调整 `DEEPSEEK_BASE_URL` 和 `DEEPSEEK_MODEL`） |
| **数据策略** | **内置精选种子 + 可扩展 JSON 导入结构** | 先用内置精选数据把全流程跑通，同时保留 `importContentPackJson` 便于后续扩充大规模词书与演讲库 |
| **发版命名与开源节奏** | **已切换 Public（MIT）并发布 `v0.1.0`；Release 四件套采用无版本号固定文件名** | 固定文件名（`AZ-Setup-x64.exe`、`AZ-windows-x64.zip`、`AZ-android.apk`、`SHA256SUMS.txt`）让 README 直链永久指向最新版；Windows 配置落盘至 `%APPDATA%\AZ\.env`；产品截图待 Phase 1 完成后补齐，CI 自动打包放 Phase 4 |

---

## 4. 下一步开发计划

### Phase 1：基础入门三件套（下一个立即开展）
1. **字母与音标模块**（`lib/features/phonetics/`）
   - 分 Tab 展示：26 字母 / 20 元音 / 28 辅音（共 48 国际音标）
   - 卡片展示符号、分组标签、口型发音要领，点击符号/例词调用 `AzTtsService` 真人感朗读（支持慢听模式），记录学习日志
2. **词性模块**（`lib/features/pos/`）
   - 8 大核心词性（重点突出 `be 动词`、名词、动词、形容词等）列表与详情页
   - 规则卡片渲染 + 每条双语例句配一键发音与慢速跟读
3. **语法模块**（`lib/features/grammar/`）
   - 按主题分章节树状导航（支持主章/子节层级）、级别徽章（A1–C1）、Markdown 内容渲染、例句点读
   - 接入 `user_progress_states` 实现章节「已学完」打卡与进度条统计

### Phase 2：核心高频模块
4. **单词模块**（`lib/features/vocabulary/`）：列表搜索、详情卡片（英文释义、趣味记忆法、记忆技巧、例句、美/英音切换）、收藏/掌握度切换与复习队列。
5. **句子翻译与 AI 对话模块**（`lib/features/translator/`）：调用 `DeepSeekService` 实现中英互译、句型解析、AI 英语对话、译文朗读与历史收藏持久化至 `az_user.db`。

### Phase 3：阅读与精听进阶模块
6. **著名英语演讲模块**（`lib/features/speeches/`）：原文/中文对照切换、逐句播放与高亮同步、点击任意句子朗读/跳转、单句循环。
7. **听力中心模块**（`lib/features/listening/`）：聚合演讲/词句听力清单、强化缓慢听力模式、AB 复读、断点续听。
8. **英语学习博客模块**（`lib/features/blog/`）：分类阅读、字号行距调节、阅读进度保存、点选单词联动查词。

### Phase 4：学习闭环与自动化发版
- 第二步云端自动同步（`CloudSyncTransport`：WebDAV 首选 / GitHub 私有仓库备选）、首页学习统计看板、Windows 快捷键适配、配置 Android 正式 Release 签名与 GitHub Actions 自动化 Windows + Android 双端构建发版。
