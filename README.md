<div align="center">

<img src="assets/icon.svg" width="80" height="80" alt="AZ 图标" />

<h1>AZ English Learning</h1>

<p>当前版本 v0.1.1 · Windows / Android · MIT 开源</p>

<p><strong>从 A 到 Z 系统学好英语 —— 一套代码支持 Windows 与 Android 的跨平台开源英语学习软件</strong></p>

<p>
  <a href="https://github.com/liquor8486/az/releases/latest/download/AZ-Setup-x64.exe"><strong>⬇ 下载 Windows 安装包 (x64)</strong></a>（<a href="https://github.com/liquor8486/az/releases/latest/download/AZ-windows-x64.zip">便携版 ZIP</a>） •
  <a href="https://github.com/liquor8486/az/releases/latest/download/AZ-android.apk"><strong>⬇ 下载 Android 版 (APK)</strong></a>
</p>

<p>
  <a href="https://github.com/liquor8486/az/releases/latest">全部发行包</a> ·
  <a href="CHANGELOG.md">版本更新</a> ·
  <a href="docs/使用说明.md">使用说明</a> ·
  <a href="ARCHITECTURE.md">架构设计</a> ·
  <a href="CONTRIBUTING.md">参与贡献</a> ·
  <a href="https://github.com/liquor8486/az/issues">反馈问题</a>
</p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Windows%20%7C%20Android-success" alt="Platforms" />
  <a href="https://github.com/liquor8486/az/releases/latest"><img src="https://img.shields.io/badge/Release-v0.1.1-0d9488" alt="Latest Release" /></a>
</p>

</div>

<img src="docs/screenshots/desktop-home.png" alt="AZ Windows 桌面端首页：自适应侧栏、预置双库内容概览与全局迷你播控条" width="100%" />

---

## 系统打通「音标 → 词性 → 语法 → 词汇 → 精听」学习闭环

**AZ** 基于 Flutter 单一代码库同时原生覆盖 **Windows 桌面端与 Android 移动端**。底层采用 **双 SQLite 数据库物理隔离**（`az_content.db` 教材内容库 + `az_user.db` 用户记录库），升级词库或导入扩展内容包绝不丢失你的背词与打卡进度。

| 基础入门（Phase 1） | 词汇与 AI（Phase 2） | 精听与阅读（Phase 3） |
| :--- | :--- | :--- |
| **字母与音标**：26 字母 + 48 国际音标（IPA），配口型要领、真人感发音与例词跟读 | **趣味单词**：英文释义、中文释义、趣味记忆法、词根联想技巧与双语例句 | **著名英语演讲**：经典演讲原文 + 中文翻译对照，支持逐句时间轴高亮与单句循环 |
| **词性详解**：名词、be 动词、实义动词、形容词、副词、代词、介词、连词规则与点读 | **句子翻译与 AI 对话**：接入本机 DeepSeek API，支持中英互译、句型拆解与对话陪练 | **英语学习博客**：学习方法与文化文章阅读，支持字号排版、阅读进度与点词联动 |
| **系统语法**：按主题分章节结构化讲解，支持 Markdown 排版与章节打卡 | **生词进度与收藏**：确定性 `word_key` 追踪掌握度与复习队列 | **听力中心**：聚合全应用音频，专攻缓慢听力与 `0.5x–2.0x` 无级变速精听 |

---

## 真人感发音开箱即用，全应用支持 0.5x–2.0x 缓慢听力

内置纯 Dart 实现的 **Edge Neural TTS** 客户端（美/英多款微软神经音色），无需注册、无需配置任何 API Key 即可获得自然真人感读音；首次合成自动缓存为本地 `.mp3` 文件实现零流量离线秒播，断网时自动兜底系统语音。

所有音频统一由 **`media_kit (libmpv)`** 驱动，底部常驻全局迷你播控条，支持 **`0.5x–2.0x` 变速不变调**、单句循环，以及一键开启**「缓慢听力模式」**（默认 `0.70x`，可自定义 `0.50x–0.85x`）。

<img src="docs/screenshots/desktop-tts-studio.png" alt="AZ 深色模式下的今日精选词卡与 Edge Neural TTS 实时语音试听台" width="100%" />

---

## 个人中心与独立设置中心（跨端互通 + 应用内 SHA-256 校验更新）

- **个人中心（专注学习资产）**：聚合个人资料、连续打卡与学习时长统计、近 7 天学习趋势以及生词本、收藏金句、专题进度与学习流水。
- **独立设置中心（六大标准分组）**：清晰划分为 **外观、音频、学习、AI、数据、关于与更新**：
  - **跨端数据互通（`.azbackup.json`）**：白名单导出 5 张同步表并附带 **SHA-256 校验和**；导入前展示 **Dry-Run 变更预览**，单事务按 **LWW（最新 UTC 时间戳胜出）** 合并并正确传播软删除墓碑。
  - **本机隐私严格隔离**：DeepSeek API Key 仅保存在本机（Windows 写入用户可写目录 `%APPDATA%\AZ\.env`，Android 存于设备私有存储），绝不进入备份文件、绝不上传或云同步。
  - **应用内下载校验与自动拉起安装**：启动时可自动静默查询 GitHub Releases 最新正式版；点击「下载更新」直接在应用内流式下载对应平台安装包（实时进度条与取消支持），自动比对 `SHA256SUMS.txt` 校验 SHA-256 后拉起安装程序。

<img src="docs/screenshots/desktop-profile.png" alt="AZ 个人中心：资料卡、学习统计看板与收藏记录" width="100%" />

---

## 📦 下载与安装

点击下方固定链接，**始终直达最新版本安装包**（也可前往 [**GitHub Releases**](https://github.com/liquor8486/az/releases) 查看历史版本与更新日志）：

| 平台 | 最新版直链下载 | 安装说明 |
| :--- | :--- | :--- |
| **Windows 安装包（推荐，64 位）** | [**下载 AZ-Setup-x64.exe**](https://github.com/liquor8486/az/releases/latest/download/AZ-Setup-x64.exe) | 简体中文安装向导，支持自选安装目录、可选创建桌面快捷方式与开始菜单入口，自带完整卸载程序 |
| **Windows 便携版（备选，64 位）** | [**下载 AZ-windows-x64.zip**](https://github.com/liquor8486/az/releases/latest/download/AZ-windows-x64.zip) | 绿色免安装，解压到任意纯英文目录 → 双击运行 `az.exe` |
| **Android** | [**下载 AZ-android.apk**](https://github.com/liquor8486/az/releases/latest/download/AZ-android.apk) | 下载后在手机上允许安装未知来源应用，点击安装即可 |

> ⚠️ **Windows SmartScreen 提示说明**：本软件为个人开源项目，暂未购买商业代码签名证书。首次运行 `AZ-Setup-x64.exe` 若弹出「Windows 已保护你的电脑」提示，点击 **「更多信息」→「仍要运行」** 即可继续安装。
>
> 🔒 **完整性校验**：可同时下载 [**SHA256SUMS.txt**](https://github.com/liquor8486/az/releases/latest/download/SHA256SUMS.txt) 核对安装包 SHA-256 哈希值。

### 🔑 可选配置：启用 DeepSeek 翻译与 AI 对话

Edge Neural TTS 真人感读音**开箱即用，无需任何配置**。  
如需使用「句子翻译」与「AI 对话」功能：
- **Windows 桌面端**：打开 App → 进入 **设置 → AI** → 在「DeepSeek 本机配置」中填入 Key 并点击 **保存到本机**（自动写入用户可写目录 `%APPDATA%\AZ\.env`，无需修改安装目录；也可参考 [`.env.example`](.env.example) 手动编辑该文件）。
- **Android 移动端**：打开 App → 进入 **设置 → AI** → 在「DeepSeek 本机配置」中输入 Key 并点击 **保存到本机**（仅保存在你的设备本地，绝不导出、绝不同步、绝不上传）。

详细操作请参阅 [**使用说明**](docs/使用说明.md) 与 [**已知问题**](docs/已知问题.md)。

---

## 📚 文档与工程资料

| 文档 | 说明 |
| :--- | :--- |
| [**使用说明**](docs/使用说明.md) | Windows / Android 安装、缓慢听力试听、DeepSeek Key 本地配置、跨端备份导入导出教程 |
| [**已知问题**](docs/已知问题.md) | Windows SmartScreen 未签名提示、Android 预览版 debug 签名说明与当前阶段限制 |
| [**开发指南**](docs/开发指南.md) | Flutter / VS 2022 / Android SDK / Inno Setup 环境搭建、调试测试与 `tools/` 一键打包门禁 |
| [**架构设计 (ARCHITECTURE.md)**](ARCHITECTURE.md) | 双数据库物理隔离、LWW 同步引擎、三层 TTS 缓存与 `media_kit` 统一音频引擎设计 |
| [**更新记录 (CHANGELOG.md)**](CHANGELOG.md) | 按语义化版本记录的完整发版变更历史 |
| [**贡献指南 (CONTRIBUTING.md)**](CONTRIBUTING.md) | 分模块开发规范、安全红线、提交约定与 PR 检查清单 |

---

## 🧱 技术栈

| 领域 | 选型 | 说明 |
| :--- | :--- | :--- |
| **跨平台 UI 框架** | **Flutter (Dart)** | 单一代码库原生渲染 Windows / Android，自适应桌面侧边栏与移动底部栏 |
| **状态管理与路由** | **Riverpod 3** + **GoRouter** | 强类型响应式状态管理与声明式嵌套 Shell 路由 |
| **本地数据库** | **Drift (SQLite3)** | 双库分离设计（`az_content.db` 预置内容库 + `az_user.db` v2 可同步用户库），支持 JSON 内容包热扩展 |
| **音频播放引擎** | **media_kit (libmpv)** | Windows / Android 双端统一支持 `0.5x–2.0x` 变速不变调、毫秒级 Seek 与缓慢听力模式 |
| **真人感读音 (TTS)** | **Edge Neural TTS** + 本地缓存 + `flutter_tts` | 免配置微软神经语音（美/英多音色），首次合成自动落盘缓存，离线自动兜底系统语音 |
| **AI 与翻译** | **DeepSeek API（OpenAI 兼容）** | 仅存本机 `%APPDATA%\AZ\.env` 或设备私有存储，支持中英互译、句型解析与英语对话 |

---

## 🗺️ 开发路线图

- [x] **Phase 0 & 0.5：工程底座 + 个人中心与双端发版底座（已完成）**
  - Flutter Windows / Android 双端工程骨架、Drift 双数据库隔离与精选种子数据
  - `media_kit` 全局 `0.5x–2.0x` 变速引擎、缓慢听力模式与免配置 Edge Neural TTS 缓存
  - 个人中心（资料/学习统计/收藏记录/可同步偏好）、`.azbackup.json` LWW 跨端备份互通与应用内更新检查
  - 简体中文 Inno Setup 安装包（`AZ-Setup-x64.exe`）、`tools/` 自动化验收门禁与 GitHub Actions CI/Release 流水线
- [ ] **Phase 1：基础入门模块**
  - 字母与 48 国际音标互动卡片、口型要领、例词跟读
  - 词性详解与双语例句点读
  - 语法章节阅读、Markdown 排版与学习完成打卡
- [ ] **Phase 2：核心高频模块**
  - 单词卡片与全文检索（英文释义、趣味记忆法、记忆技巧、例句、美/英音切换、收藏与掌握状态）
  - DeepSeek 句子中英互译、句型解析、AI 英语对话、翻译历史与收藏夹
- [ ] **Phase 3：阅读与精听进阶**
  - 著名英语演讲原文/中文对照、逐句高亮跟随、点击跳转与单句循环
  - 听力中心（缓慢听力专场、AB 复读、播放清单与断点续听）
  - 英语学习博客阅读（字号调节、阅读进度与点击查词联动）
- [ ] **Phase 4：云同步与体验打磨**
  - 第二步云端自动同步（`CloudSyncTransport`：WebDAV 首选 / GitHub 私有仓库备选）
  - Windows 快捷键适配与 Android 正式 Release 签名配置

---

## 📄 开源协议

本项目基于 [**MIT License**](LICENSE) 开源，欢迎自由使用、修改与二次开发。
