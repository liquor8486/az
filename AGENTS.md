# AGENTS.md — AZ 跨平台英语学习软件开发指南

本文件供所有参与本项目的 AI 编程助手（Antigravity / Codex / Claude Code 等）和人类开发者在接手工作前必读。开始写代码前，请先阅读本文件与 [`PROGRESS.md`](PROGRESS.md)。

---

## 1. 项目目标

开发一款名为 **AZ** 的跨平台英语学习软件，**一套代码同时支持 Windows (PC) 与 Android 双端**（iOS 暂缓/当前阶段不做），覆盖以下核心功能模块：

1. **字母与音标**：26 个英文字母 + 48 个国际音标（IPA），每个带发音、口型要领与例词
2. **词性**：名词、be 动词、实义动词、形容词、副词、代词、介词、连词的讲解与双语例句
3. **语法**：按主题分章节讲解（支持两级目录与 Markdown 排版）
4. **单词**：英文释义、中文释义、趣味记忆法、记忆技巧、双语例句、真人感读音（Edge Neural TTS）
5. **句子翻译与 AI 对话**：中英互译、句型要点拆解、AI 英语对话（接入用户本地 DeepSeek API）
6. **英语学习博客**：学习方法与英文文章阅读、阅读进度记录与点词联动
7. **著名英语演讲**：演讲原文 + 音频 + 中文翻译对照 + 逐句时间轴同步高亮
8. **听力中心**：专属**缓慢听力模式**，全应用所有音频均支持 **0.5x–2.0x 变速不变调**

---

## 2. 技术栈与关键版本约束

| 领域 | 选型与版本 | 关键注意事项 |
| :--- | :--- | :--- |
| **框架与语言** | **Flutter 3.50.2 / Dart 3.14.2** | **重要**：Flutter 3.50 中 `package:flutter/material.dart` 已标记弃用，所有 UI 文件请统一 `import 'package:material_ui/material_ui.dart';` |
| **状态管理** | **flutter_riverpod 3.5.0** | 使用 Riverpod 3 现代写法（`Notifier` / `AsyncNotifier` / `Provider` / `FutureProvider`），不要使用已废弃的 `StateProvider` / `StateNotifierProvider` |
| **路由导航** | **go_router 18.2.0** | 基于 `ShellRoute` 挂载自适应框架 [`AzAdaptiveShell`](lib/app/shell/az_adaptive_shell.dart) |
| **本地数据库** | **Drift 2.36.0 + sqlite3 3.9.3** | **双库分离**：内容库 `az_content.db`（[`content_db.dart`](lib/data/db/content_db.dart)）与可同步用户库 `az_user.db` v2（[`user_db.dart`](lib/data/db/user_db.dart)）。所有可同步用户表均含 `syncId` + UTC `updatedAt` + 软删除 `deletedAt` + `deviceId`，冲突遵循 LWW（新者胜出） |
| **跨端互通** | **UserSyncEngine + file_picker 13** | [`UserSyncEngine`](lib/core/sync/user_sync_engine.dart) 负责 `.azbackup.json` 白名单导出、SHA-256 校验与事务级 LWW 合并；第二步云同步统一实现 [`CloudSyncTransport`](lib/core/sync/cloud_sync_transport.dart)（WebDAV 首选 / GitHub 私有仓库备选） |
| **音频播放** | **media_kit 1.2.6 + media_kit_libs_audio** | Windows / Android 双端统一封装在 [`AzAudioController`](lib/core/audio/az_audio_controller.dart)，严格保持 `setPitch(1.0)` + `setRate(0.5..2.0)` 变速不变调 |
| **真人感 TTS** | **Edge Neural TTS + 本地缓存 + flutter_tts** | 免配置 WebSocket 客户端 [`EdgeTtsClient`](lib/core/tts/edge_tts_client.dart)，经 [`AzTtsService`](lib/core/tts/az_tts_service.dart) 缓存为本地 `.mp3` 后交由 `AzAudioController` 播放，自动继承 0.5x–2.0x 与缓慢听力模式；离线兜底 `flutter_tts` |
| **AI 与翻译** | **DeepSeek API（OpenAI 兼容）** | 封装在 [`DeepSeekService`](lib/core/ai/deepseek_service.dart)，配置来自 [`EnvConfig`](lib/core/config/env_config.dart) |

---

## 3. 目录结构与核心文件索引

```text
az/
├── .env.example                 # 环境变量公开模板（提交入库）
├── .env                         # 本地私密配置（已被 .gitignore 忽略，绝不提交）
├── AGENTS.md                    # 本开发与交接指南
├── PROGRESS.md                  # 阶段进度、决策记录与后续计划（每 Phase 必更新）
├── assets/
│   └── seed/                    # 预置精选 JSON 种子数据（可热扩展）
│       ├── phonetics.json       # 26 字母 + 48 国际音标
│       ├── parts_of_speech.json # 8 大核心词性
│       ├── grammar.json         # 5 个语法主题章节
│       ├── words.json           # 10 个趣味记忆高频词
│       ├── speeches.json        # 3 篇经典双语演讲（含逐句时间轴）
│       └── blogs.json           # 3 篇英语学习博客
├── lib/
│   ├── main.dart                # 入口：ensureInitialized + MediaKit.ensureInitialized
│   ├── app/
│   │   ├── app.dart             # MaterialApp.router 与明暗主题
│   │   ├── router.dart          # GoRouter 路由表（10 个顶层页面）
│   │   ├── shell/az_adaptive_shell.dart  # PC NavigationRail / 移动端 NavigationBar+Drawer + 底部迷你播放器
│   │   └── theme/az_theme.dart  # 主题与 IPA 字体回退栈
│   ├── core/
│   │   ├── ai/deepseek_service.dart      # DeepSeek 翻译与对话客户端
│   │   ├── audio/az_audio_controller.dart # 全局 0.5x-2.0x 变速与缓慢听力控制器
│   │   ├── config/env_config.dart        # 本地 .env 与移动端配置读取（脱敏）
│   │   ├── sync/
│   │   │   ├── user_sync_engine.dart     # .azbackup.json 白名单导出、SHA-256 校验与 LWW 合并引擎
│   │   │   └── cloud_sync_transport.dart # 第二步云端自动同步传输层抽象接口
│   │   ├── tts/edge_tts_client.dart      # Edge Neural TTS 纯 Dart 协议客户端
│   │   ├── tts/az_tts_service.dart       # 三层 TTS 缓存与离线兜底调度器
│   │   └── widgets/
│   │       ├── global_mini_player.dart   # 全局底部迷你播控条
│   │       └── speed_control_sheet.dart  # 0.5x-2.0x 倍速与缓慢听力调节面板
│   ├── data/
│   │   ├── db/
│   │   │   ├── content_db.dart (+ .g.dart)
│   │   │   ├── user_db.dart (+ .g.dart)  # schema v2 可同步用户库 + 统计聚合
│   │   │   ├── database_providers.dart
│   │   │   └── tables/{content_tables.dart, user_tables.dart}
│   │   └── seed/seed_data_loader.dart    # 幂等种子初始化 + JSON 内容包扩展导入
│   └── features/
│       ├── home/home_page.dart           # 首页看板 + TTS/慢听测试台
│       ├── profile/                      # 个人中心（资料/统计/收藏记录/设置/备份互通）
│       │   ├── providers/profile_providers.dart
│       │   └── presentation/profile_page.dart
│       └── placeholders/module_placeholder_page.dart  # 待实现模块占位页（逐 Phase 替换）
└── test/
    ├── phase0_core_test.dart             # Phase 0 核心单元测试
    └── user_sync_engine_test.dart        # 跨端 LWW 合并、软删除、校验和与防泄露测试
```

---

## 4. 模块划分与开发规范

### 4.1 Feature-First 分模块目录规范
每个业务模块落地时，在 `lib/features/<module>/` 下按需组织为：
- `providers/`：Riverpod 状态与数据查询 Provider
- `presentation/`（或 `ui/`）：页面与模块专属组件
- 完成后替换 `lib/app/router.dart` 中对应的 `ModulePlaceholderPage`

### 4.2 公共底座复用规范（严禁重复造轮子）
- **所有发音/朗读**：一律调用 `ref.read(azTtsServiceProvider).speak(...)` 或 `ref.read(azAudioProvider.notifier).playFile/playUrl(...)`，确保全应用音频**自动接入底部迷你播放器、0.5x–2.0x 变速不变调与缓慢听力模式**。
- **双库边界与同步规范**：
  - 预置/可扩展教学内容写入 `ContentDatabase`（`az_content.db`）。
  - 所有用户产生的数据（个人资料、单词进度、翻译句子、学习流水、断点续听与收藏）一律通过 `UserDatabase`（`az_user.db` v2）的同步感知方法写入，自动维护 `syncId`、`updatedAt`（UTC 毫秒）、`deletedAt`（软删除）与 `deviceId`。
  - 单词进度使用确定性自然键 `wordKey`（小写单词拼写），不要绑定内容库自增 `wordId`。
  - 删除用户数据时必须使用软删除（写入 `deletedAt` 并刷新 `updatedAt`），避免跨端合并时旧数据复活。
  - **绝对禁止**将 `DEEPSEEK_API_KEY` 或 `audio_cache_entries` 写入任何导出或同步载荷。
- **自适应布局**：所有页面必须同时适配 Windows 宽屏（`>= 880px`）与手机窄屏（`< 880px`），避免硬编码固定像素宽度导致移动端溢出。
- **数据扩展性**：新增预置内容优先放入 `assets/seed/*.json` 并递增 `SeedDataLoader.currentSeedVersion`（或使用 `importContentPackJson(...)`），不要把大段教材文本硬编码进 Widget。

### 4.3 提交与交接规范
1. 修改 Drift 表结构后，必须重新运行 `dart run build_runner build`。
2. 每次提交前必须保证 `flutter analyze`（0 issues）与 `flutter test` 全部通过。
3. **每完成一个 Phase，必须同步更新 [`PROGRESS.md`](PROGRESS.md)**（记录完成项、测试结果、新增决策与下一步计划）后再提交。

---

## 5. 安全红线与环境注意事项

> [!CAUTION]
> **API Key 与密钥红线（最高优先级）**
> 1. `DEEPSEEK_API_KEY` 只允许放在本地 `.env` 文件（桌面端）或设备本地 `SharedPreferences`（移动端设置页）。
> 2. **绝对禁止**把任何真实 API Key 写死进代码、注释、测试用例或 `README.md`。
> 3. **绝对禁止**把 `.env` 加入 `pubspec.yaml` 的 `flutter: assets:` 中（否则会被打包进安装包泄露）。
> 4. 每次 `git push` 前，确认 `git ls-files .env` 输出为空，且 `.gitignore` 持续排除 `.env`、`/build/`、`tts_cache/`、`*.db`、`*.exe`、`*.apk`。

### Windows 构建注意事项
- 项目路径必须是**纯英文无空格**（当前路径 `D:\T3code\az`），避免 CMake / Android 工具链因中文路径报错。
- 需要开启 Windows **开发人员模式**（Flutter 插件符号链接依赖）。
- `flutter_tts` Windows 构建依赖 `nuget.exe`（已安装至 `C:\src\tools\nuget.exe` 并加入用户 `PATH`）。
- 国内网络环境已配置用户级官方镜像：
  - `PUB_HOSTED_URL=https://pub.flutter-io.cn`
  - `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`

---

## 6. 常用构建、测试与运行命令

```powershell
cd D:\T3code\az

# 获取依赖
flutter pub get

# 修改 Drift 表结构后重新生成 *.g.dart
dart run build_runner build

# 静态分析与单元测试（提交前必跑）
flutter analyze
flutter test

# Windows 桌面端运行 / 编译
flutter run -d windows
flutter build windows --debug
flutter build windows --release

# Android 打包（需安装 Android Studio + Android SDK）
flutter build apk --release
```

> 注：当前阶段**暂不做 iOS 平台**，开发与测试仅需关注 Windows (PC) 与 Android。
