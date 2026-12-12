# 更新记录 (Changelog)

本项目遵循 [语义化版本 (SemVer)](https://semver.org/lang/zh-CN/) 规范记录每个正式版本的变更，并在每次发布 GitHub Release 时同步更新本文件。

完整安装包与历史版本请前往 [**GitHub Releases**](https://github.com/liquor8486/az/releases)。

---

## [Unreleased]

### 视觉与交互升级
- 彻底重构空间架构与设计系统（`AzTheme` + `AzAdaptiveShell` + Windows 11 原生标题栏联动）：
  - **去后台侧栏化**：桌面端升级为**顶部悬浮分段胶囊导航**（`探索 / 基础 / 词汇 / 精听 / 我的` + 分组子胶囊）与**底部居中细长悬浮播控胶囊**，消除内容裁切与压迫感。
  - **Windows 11 原生标题栏联动**：通过 `flutter_window.cpp` 接入 `DWMWA_CAPTION_COLOR` / `DWMWA_USE_IMMERSIVE_DARK_MODE`，浅色与深色模式下标题栏自动无缝融入应用画布，彻底告别白底黑框割裂感。
  - **克制单色墨黑 + 唯一品牌翡翠青点缀**：浅色采用柔和顶部薄荷雾白渐变（`#EAF3F2 → #F6F7F9`）+ 悬浮纯白玻璃卡 + 墨黑主按钮；深色采用烟熏中性炭（`#121316`）+ 象牙白主按钮，去除彩虹杂色。
  - **首屏杂志级编辑排版**：左侧 60% 为 Georgia 衬线大词头「今日词卡」（直连预置词库，支持翻词、美/英音朗读与左侧细线记忆引语），右侧 40% 为 Apple 分段式「Voice Lab 自由试听台」，下方为单排 4 步编号学习路径（`01–04`），1280×720 首屏完整呈现零裁切。
  - **个人中心双栏 Bento 布局**：桌面端左右分栏展示学习看板、收藏记录、偏好/本机 DeepSeek 配置及跨端互通与版本更新，同步刷新 `docs/screenshots/` 下三张实拍图。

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

[Unreleased]: https://github.com/liquor8486/az/compare/v0.1.0...HEAD
[v0.1.0]: https://github.com/liquor8486/az/releases/tag/v0.1.0
