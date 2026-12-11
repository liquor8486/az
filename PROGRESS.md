# PROGRESS.md — AZ 项目开发进度与关键决策记录

> **维护约定**：每完成一个 Phase（或重要里程碑），必须同步更新本文件后再执行 `git commit` 与 `git push`。

---

## 1. 当前总览

- **当前阶段**：**Phase 0 已完成并验收通过** ✅
- **下一阶段**：**Phase 1（字母与音标 → 词性 → 语法）** ⏳
- **仓库状态**：GitHub **私有仓库** `https://github.com/liquor8486/az`（计划核心功能制作完成后再切换为 Public 开源）
- **本机路径**：`D:\T3code\az`

| 阶段 | 模块范围 | 状态 |
| :--- | :--- | :---: |
| **Phase 0** | Windows 环境搭建、工程骨架、`.env` 安全隔离、Drift 双库与种子数据、音频变速/缓慢听力引擎、Edge Neural TTS 缓存、DeepSeek 客户端、自适应壳与 Windows 编译运行验证 | ✅ 已完成 |
| **Phase 1** | 字母与国际音标、词性详解、英语语法章节 | ⏳ 下一步 |
| **Phase 2** | 单词趣味记忆（释义/记忆法/技巧/例句/TTS/生词进度）、句子翻译与 AI 对话（DeepSeek） | ⬜ 待开始 |
| **Phase 3** | 著名英语演讲（原文/译文/音频逐句同步）、听力中心（缓慢听力专场/AB 复读）、学习博客阅读 | ⬜ 待开始 |
| **Phase 4** | 首页学习看板与统计闭环、Windows 快捷键、Windows + Android 双端打包（Releases 发布）、切换仓库公开 | ⬜ 待开始 |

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

---

## 3. 已做出的关键架构与产品决策

| 决策项 | 最终方案 | 原因与约束 |
| :--- | :--- | :--- |
| **目标平台** | **Windows (PC) + Android 双端（iOS 暂缓不做）** | 聚焦 Windows 桌面端与 Android 手机端打磨体验，降低初期多端打包与签名维护成本；Flutter 代码架构仍天然保留未来扩展 iOS 的能力 |
| **跨平台框架** | **Flutter (Dart)** | 一套代码稳定覆盖 Windows / Android，桌面端与移动端 UI 一致性及生态远优于 RN-Windows |
| **本地数据库** | **Drift (SQLite3) 双库分离** | `az_content.db` 与 `az_user.db` 分离，升级词库或导入内容包绝不覆盖用户学习记录；三端原生一致 |
| **音频变速引擎** | **media_kit (libmpv)** | 原生统一支持 Windows / Android / iOS 的 `0.5x–2.0x` 变速不变调与精准进度定位 |
| **真人感读音** | **免配置 Edge Neural TTS + 本地缓存 + 系统 TTS 兜底** | 无需额外付费 Key 即可获得真人感美/英音；缓存 `.mp3` 复用且统一走 `media_kit` 实现倍速/慢听 |
| **翻译与 AI 对话** | **DeepSeek API（本地 `.env`）** | 用户已有 Key；仅存本地 `.env` 或移动端设备本地设置，绝不写死入代码、绝不提交 GitHub（注：若使用第三方 OpenAI 兼容平台如火山方舟，可在 `.env` 或设置页调整 `DEEPSEEK_BASE_URL` 和 `DEEPSEEK_MODEL`） |
| **数据策略** | **内置精选种子 + 可扩展 JSON 导入结构** | 先用内置精选数据把全流程跑通，同时保留 `importContentPackJson` 便于后续扩充大规模词书与演讲库 |
| **开源节奏** | **先建 Private 私有仓库开发，完成后再切换 Public（MIT）** | 提前做好开源规范（MIT、README、无密钥泄露），待核心模块完善并补齐截图和 Releases 安装包后一键公开 |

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

### Phase 4：学习闭环与发版公开
- 首页学习统计看板、Windows 快捷键适配、补齐截图至 `docs/screenshots/`、打包 Windows ZIP 与 Android APK 发布到 GitHub Releases，并将仓库切换为 **Public**。
