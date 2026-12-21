<div align="center">

<img src="assets/icon.svg" width="80" height="80" alt="AZ 图标" />

<h1>AZ English Learning</h1>

<p>当前版本 v0.2.3 · Windows / Android · MIT 开源</p>

<p><strong>极简专注的跨平台英语学习应用 —— 五栏清晰架构，打通「今日任务 · 拍照识词 · 闯关路径 · 核心 2000 词 FSRS · 精听 · 当月打卡」闭环</strong></p>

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
  <a href="https://github.com/liquor8486/az/releases/latest"><img src="https://img.shields.io/badge/Release-v0.2.3-0071E3" alt="Latest Release" /></a>
</p>

</div>

<img src="docs/screenshots/desktop-today.png" alt="AZ v0.2.3 苹果式今日页：纯文字左侧导航、今日一词白卡与四行任务白卡" width="100%" />

---

## 全新五栏架构：今日 · 学习 · 单词 · 真题 · 我的

**AZ v0.2.3** 采用全新 **苹果式极简风格** 界面与蓝底白字 **AZ** 新图标，保持双端纯文字导航，聚焦「浅灰底、纯白圆角卡片、无衬线清晰层级、多留白」的设计原则，采用 **双 SQLite 数据库物理隔离**（`az_content.db` 离线词库与内容库 + `az_user.db` 用户学习进度与打卡库），词库版本升级绝不覆盖你的学习与复习记录。

### 当前已实现功能（v0.2.3 可用）

| 模块 | 当前已实现能力 |
| :--- | :--- |
| **今日（首页）** | 接入本地真实数据（连续打卡天数、今日学习时长、今日单词数、累计单词与累计时长）；四行「今日任务」（新词 / 复习 / 学习关卡 / 听力）全部接真并一键直达；完成任意一项任务自动打卡（无手动补卡）；首页直达「拍照识词」与「拍照单词合集」。 |
| **拍照识词（简化版，v0.2.1 新增）** | 支持 Android 拍照/相册选图、Windows 本地选图（无摄像头安全降级）；复用本机自配 AI Key（支持视觉模型的 OpenAI 兼容接口，不做免费额度与账号系统），识别图中主要物体 **1 个主词 + 最多 3 个备选词**；优先查本地核心 2000 词库补全音标与释义（查不到回退 AI 释义），支持 Edge TTS 发音、改选/手改单词；保存至「拍照单词」合集网格与详情页（防重复加入生词本、可删记录）；照片仅存本机目录，`.azbackup.json` 备份只带单词与时间、绝不打包照片本体，导入无原图记录自动显示占位图与说明。 |
| **学习（闯关路径前段 + 精听）** | 按 **48 国际音标 → 拼读规则 → 核心词性 → 句子成分 → 核心时态（前段）** 顺序推进，**前 10 关完整可用**（音标 4 关完整覆盖 48 音标且每音标可点读、拼读 2 关、词性 2 关、句子成分 1 关、一般现在时/现在进行时 1 关）；每关包含「讲解 → 选择/填空小练习 → 过关测验」，测验通过解锁下一关，未解锁关卡灰显；底部保留 **经典英语演讲精听** 与 **0.5x–2.0x 变速不变调缓慢听力**。 |
| **单词（离线核心 2000 词 + FSRS）** | 以开源 **ECDICT（MIT）** 为底座，按词频 + 四六级标记筛选 **2000 核心词** 随应用离线打包（版本 `2026.12.2`，已对释义分段去重）；一屏一词「单词卡」支持 Edge Neural TTS 真人发音与一键加入/移出「生词本」；采用开源 **FSRS-4.5 官方默认 17 参数**（忘了 / 模糊 / 记得）排期复习并持久化；支持在「我的 → 设置 → 学习」调整每日新词量（默认 20）。 |
| **前台计时与学习日历** | 在单词卡、学习关卡、精听三个场景独立前台计时，切后台立即暂停（不后台偷计时），退出场景一次性结算到今日与累计时长；「我的」页内置 **当月学习日历**（仅展示当月日期与本月已打卡/未打卡月度汇总，不按周拆），与今日页数据 100% 同源一致。 |
| **跨端备份与应用内更新** | 「我的 → 设置」六大分组（外观/音频/学习/AI/数据/关于与更新）：支持 `.azbackup.json` 白名单导出与 SHA-256 校验导入（LWW 合并，多端同日合并按日去重绝不算重打卡天数）；支持应用内检查更新、流式下载、SHA-256 校验与自动拉起安装（含 GitHub API 403 限流降级）。 |

### 规划中功能（二期及后续版本，当前未上线）

> 以下功能在应用中已预留清晰入口或占位提示，**当前版本尚未实现**，不会以假数据或 AI 现场拼凑充数：

- **真题模块**：底部「真题」Tab 当前为占位页，后续规划历年四六级等真题练习与解析。
- **AI 陪练与单词卡例句/记忆法**：当前单词卡例句区明确显示「例句待补充」，AI 陪练及结构化例句/记忆法将在后续版本补齐。
- **学习路径后续关卡（第 11–14 关）**：一般过去/将来时、现在完成/过去进行时、被动语态与情态动词、从句入门，当前在路径目录中标注为「待更新」。
- **云端自动同步（WebDAV）与 Android 正式签名**：已预留 `CloudSyncTransport` 接口，将在后续版本上线。

---

## 核心界面一览（v0.2.3 苹果式风格实拍）

### 离线 2000 词单词卡与 FSRS 复习闭环

<img src="docs/screenshots/desktop-word-card.png" alt="AZ 单词卡：一屏一词、Edge Neural TTS 发音、例句待补充占位与 FSRS 忘了/模糊/记得排期" width="100%" />

### 闯关式学习路径（48 音标至时态前 10 关 + 精听）

<img src="docs/screenshots/desktop-learn-path.png" alt="AZ 学习路径总览：过关解锁下一关、未解锁灰显、48 国际音标至核心时态" width="100%" />

### 个人中心同源统计与当月学习日历

<img src="docs/screenshots/desktop-profile-calendar.png" alt="AZ 我的页：同源连续打卡/累计单词/累计时长统计与当月学习日历" width="100%" />

---

## 📦 下载与安装

点击下方固定链接，**始终直达最新正式版安装包**（历史版本与更新说明见 [**GitHub Releases**](https://github.com/liquor8486/az/releases)）：

| 平台 | 最新版直链下载 | 说明与签名状态 |
| :--- | :--- | :--- |
| **Windows 安装包（推荐，x64）** | [**下载 AZ-Setup-x64.exe**](https://github.com/liquor8486/az/releases/latest/download/AZ-Setup-x64.exe) | 简体中文安装向导，支持自选目录、桌面快捷方式与完整卸载（未购买商业代码签名证书） |
| **Windows 便携版（备选，x64）** | [**下载 AZ-windows-x64.zip**](https://github.com/liquor8486/az/releases/latest/download/AZ-windows-x64.zip) | 绿色免安装，解压到任意目录后运行 `az.exe` |
| **Android 安装包 (APK)** | [**下载 AZ-android.apk**](https://github.com/liquor8486/az/releases/latest/download/AZ-android.apk) | **当前为 Debug 调试签名构建**（`signingConfigs.debug`，尚未配置正式 Release 签名密钥） |
| **SHA-256 校验文件** | [**下载 SHA256SUMS.txt**](https://github.com/liquor8486/az/releases/latest/download/SHA256SUMS.txt) | 用于核对上述三个发行包完整性 |

> ⚠️ **Windows SmartScreen 提示**：本软件为个人开源项目，暂未购买商业签名证书。首次运行 `AZ-Setup-x64.exe` 若弹出提示，点击 **「更多信息」→「仍要运行」** 即可。
>
> ⚠️ **Android Debug 签名说明**：当前 `AZ-android.apk` 使用 Android Debug 调试密钥签名，安装时请允许「安装未知来源应用」。后续切换正式签名密钥后，升级前请先在「设置 → 数据」导出 `.azbackup.json` 备份，卸载旧版再安装新版并导入恢复。

---

## 📚 文档与技术栈

- 文档索引：[**使用说明**](docs/使用说明.md) · [**已知问题**](docs/已知问题.md) · [**开发指南**](docs/开发指南.md) · [**架构设计 (ARCHITECTURE.md)**](ARCHITECTURE.md) · [**更新记录 (CHANGELOG.md)**](CHANGELOG.md) · [**贡献指南 (CONTRIBUTING.md)**](CONTRIBUTING.md)
- 技术栈：**Flutter (Dart)** · **Riverpod 3** · **GoRouter** · **Drift (SQLite3 双库物理隔离)** · **FSRS-4.5** · **ECDICT (MIT)** · **media_kit (libmpv)** · **Edge Neural TTS**

---

## 📄 开源协议与致谢

- 本项目基于 [**MIT License**](LICENSE) 开源。
- 离线核心词库底座基于开源项目 [**ECDICT**](https://github.com/skywind3000/ECDICT)（MIT License），间隔重复算法采用开源 [**FSRS-4.5**](https://github.com/open-spaced-repetition) 官方默认参数。
