<div align="center">

<img src="assets/icon.svg" width="80" height="80" alt="AZ 图标" />

<h1>AZ English Learning</h1>

<p>当前版本 v0.1.0 · Windows / Android · MIT 开源</p>

<p><strong>从 A 到 Z 系统学好英语 —— 一套代码支持 Windows 与 Android 的跨平台开源英语学习软件</strong></p>

<p>
  <a href="https://github.com/liquor8486/az/releases/latest/download/AZ-Setup-x64.exe"><strong>⬇ 下载 Windows 安装包 (x64)</strong></a>（<a href="https://github.com/liquor8486/az/releases/latest/download/AZ-windows-x64.zip">便携版 ZIP</a>） •
  <a href="https://github.com/liquor8486/az/releases/latest/download/AZ-android.apk"><strong>⬇ 下载 Android 版 (APK)</strong></a>
</p>

<p>
  <a href="https://github.com/liquor8486/az/releases/latest">全部发行包</a> ·
  <a href="CHANGELOG.md">版本更新</a> ·
  <a href="#-下载与安装">安装说明</a> ·
  <a href="#-功能特性">功能特性</a> ·
  <a href="CONTRIBUTING.md">参与贡献</a> ·
  <a href="https://github.com/liquor8486/az/issues">反馈问题</a>
</p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Windows%20%7C%20Android-success" alt="Platforms" />
  <a href="https://github.com/liquor8486/az/releases/latest"><img src="https://img.shields.io/badge/Release-v0.1.0-0d9488" alt="Latest Release" /></a>
</p>

</div>

---

## ✨ 项目简介

**AZ** 是一款面向英语学习者的**跨平台开源英语学习工具**，基于 Flutter 单一代码库同时覆盖 **Windows PC 与 Android**（iOS 暂不提供）。  
内置离线优先的双数据库架构与精选学习内容，结合免配置的 **Edge Neural TTS 真人感读音**、**0.5x–2.0x 变速不变调缓慢听力引擎**，以及由用户本地 `.env` 驱动的 **DeepSeek 智能翻译与 AI 英语对话**，帮你打通「音标 → 词性 → 语法 → 词汇 → 翻译 → 阅读 → 精听」完整学习闭环。

---

## 🚀 功能特性

| 模块 | 核心亮点 |
| :--- | :--- |
| **字母与音标** | 完整覆盖 26 个英文字母 + 48 个国际音标（IPA），配发音口型要领、真人感读音与高频例词跟读 |
| **词性详解** | 涵盖名词、be 动词、实义动词、形容词、副词、代词、介词、连词等专题规则与双语例句点读 |
| **系统语法** | 按主题分章节结构化讲解，支持 Markdown 清晰排版、例句朗读与章节学习完成打卡 |
| **趣味单词** | 英文释义 + 中文释义 + **趣味记忆法** + **记忆技巧（词根词缀/联想）** + 双语例句 + 美/英真人感 TTS |
| **句子翻译与 AI 对话** | 接入用户自备 DeepSeek API（仅存本地 `.env`），支持中英互译、句型拆解、核心词汇提取与 AI 英语对话陪练 |
| **英语学习博客** | 精选英语学习方法与文化文章阅读，支持阅读进度保存、字号排版调节与文章内查词联动 |
| **著名英语演讲** | 经典英语演讲原文 + 音频 + 中文翻译对照，支持逐句时间轴同步高亮、点击跳转与单句循环 |
| **缓慢听力 & 倍速播放** | **全应用统一音频引擎**：支持一键开启**「缓慢听力模式」**（默认 `0.70x`，可调 `0.50x–0.85x`），所有音频均支持 **`0.5x–2.0x` 变速不变调** |
| **个人中心与跨端互通** | 个人资料与学习统计看板（连续打卡/学习时长/已掌握词数）、收藏与学习记录入口、`.azbackup.json` 导入导出（SHA-256 校验 + LWW 冲突合并 + 软删除传播） |
| **本地缓存与双库隔离** | Edge Neural TTS 合成音频自动本地缓存复用（零流量离线秒播）；学习内容库与用户记录库完全分离，DeepSeek API Key 仅存本机、绝不导出或同步 |

---

## 📸 界面预览

> 🚧 截图占位区：将你的应用截图放入 `docs/screenshots/` 目录后，取消下方图片注释即可展示。

<table>
  <tr>
    <td align="center" width="50%">
      <strong>Windows 桌面端 · 首页与缓慢听力试听台</strong><br />
      <!-- <img src="docs/screenshots/desktop-home.png" alt="Desktop Home" width="100%" /> -->
      <sub>待补充截图：<code>docs/screenshots/desktop-home.png</code></sub>
    </td>
    <td align="center" width="50%">
      <strong>Windows 桌面端 · 0.5x–2.0x 倍速与深色主题</strong><br />
      <!-- <img src="docs/screenshots/desktop-player.png" alt="Desktop Player" width="100%" /> -->
      <sub>待补充截图：<code>docs/screenshots/desktop-player.png</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Android 移动端 · 自适应底部导航</strong><br />
      <!-- <img src="docs/screenshots/mobile-home.png" alt="Mobile Home" width="55%" /> -->
      <sub>待补充截图：<code>docs/screenshots/mobile-home.png</code></sub>
    </td>
    <td align="center" width="50%">
      <strong>著名演讲精听 / 单词趣味记忆卡片</strong><br />
      <!-- <img src="docs/screenshots/module-preview.png" alt="Module Preview" width="55%" /> -->
      <sub>待补充截图：<code>docs/screenshots/module-preview.png</code></sub>
    </td>
  </tr>
</table>

---

## 📦 下载与安装

点击下方固定链接，**始终直达最新版本安装包**（也可前往 [**GitHub Releases**](https://github.com/liquor8486/az/releases) 查看历史版本与更新日志）：

| 平台 | 最新版直链下载 | 安装说明 |
| :--- | :--- | :--- |
| **Windows 安装包（推荐，64 位）** | [**下载 AZ-Setup-x64.exe**](https://github.com/liquor8486/az/releases/latest/download/AZ-Setup-x64.exe) | 标准安装向导，支持自选安装目录、可选创建桌面快捷方式与开始菜单入口，自带完整卸载程序 |
| **Windows 便携版（备选，64 位）** | [**下载 AZ-windows-x64.zip**](https://github.com/liquor8486/az/releases/latest/download/AZ-windows-x64.zip) | 绿色免安装，解压到任意纯英文目录 → 双击运行 `az.exe` |
| **Android** | [**下载 AZ-android.apk**](https://github.com/liquor8486/az/releases/latest/download/AZ-android.apk) | 下载后在手机上允许安装未知来源应用，点击安装即可 |

> ⚠️ **Windows SmartScreen 提示说明**：本软件为个人开源项目，暂未购买商业代码签名证书。首次运行 `AZ-Setup-x64.exe` 若弹出「Windows 已保护你的电脑」提示，点击 **「更多信息」→「仍要运行」** 即可继续安装。
>
> 🔒 **完整性校验**：可同时下载 [**SHA256SUMS.txt**](https://github.com/liquor8486/az/releases/latest/download/SHA256SUMS.txt) 核对安装包 SHA-256 哈希值。

### 🔑 可选配置：启用 DeepSeek 翻译与 AI 对话

Edge Neural TTS 真人感读音**开箱即用，无需任何配置**。  
如需使用「句子翻译」与「AI 对话」功能：
- **Windows 桌面端**：打开 App → 进入 **个人中心** → 在「DeepSeek API 本机配置」中填入 Key 并点击 **保存到本机**（自动写入用户可写目录 `%APPDATA%\AZ\.env`，无需修改安装目录；也可参考 [`.env.example`](.env.example) 手动编辑该文件）。
- **Android 移动端**：打开 App → 进入 **个人中心** → 在「DeepSeek API 本机配置」中输入 Key 并点击 **保存到本机**（仅保存在你的设备本地，绝不导出、绝不同步、绝不上传）。

---

## 🛠️ 从源码构建

### 1. 环境要求
- **Flutter SDK** `>= 3.24`（推荐最新 Stable，附带 Dart SDK）
- **Windows 编译**：Visual Studio 2022（勾选「使用 C++ 的桌面开发」）+ 开启 Windows「开发人员模式」+ `nuget.exe`（位于 `PATH`）
- **Android 编译**：Android Studio + Android SDK + JDK 17

### 2. 克隆仓库并准备本地配置
```bash
git clone https://github.com/liquor8486/az.git
cd az

# 复制环境变量模板，并填入你自己的 DeepSeek Key（.env 已被 .gitignore 忽略）
cp .env.example .env
```

### 3. 安装依赖并生成 Drift 数据库代码
```bash
flutter pub get
dart run build_runner build
```

### 4. 运行与打包命令
```bash
# 运行调试
flutter run -d windows        # Windows 桌面端
flutter run -d android        # Android 设备/模拟器

# 静态检查与单元测试
flutter analyze
flutter test

# 构建发布包
flutter build windows --release --build-name=0.1.0 --build-number=1  # 产物路径: build/windows/x64/runner/Release/
ISCC.exe /DMyAppVersion=0.1.0 windows\installer\az_setup.iss         # 安装包路径: releases/AZ-Setup-x64.exe（需 Inno Setup 6）
flutter build apk --release --build-name=0.1.0 --build-number=1      # 产物路径: build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧱 技术栈

| 领域 | 选型 | 说明 |
| :--- | :--- | :--- |
| **跨平台 UI 框架** | **Flutter (Dart)** | 单一代码库原生渲染 Windows / Android，自适应桌面侧边栏与移动底部栏 |
| **状态管理与路由** | **Riverpod 3** + **GoRouter** | 强类型响应式状态管理与声明式嵌套 Shell 路由 |
| **本地数据库** | **Drift (SQLite3)** | 双库分离设计（`az_content.db` 预置内容库 + `az_user.db` 用户记录库），支持 JSON 内容包热扩展 |
| **音频播放引擎** | **media_kit (libmpv)** | Windows / Android 双端统一支持 `0.5x–2.0x` 变速不变调、毫秒级 Seek 与缓慢听力模式 |
| **真人感读音 (TTS)** | **Edge Neural TTS** + 本地缓存 + `flutter_tts` | 免配置微软神经语音（美/英多音色），首次合成自动落盘缓存，离线自动兜底系统语音 |
| **AI 与翻译** | **DeepSeek API（OpenAI 兼容）** | 通过本地 `.env` 或设备本地配置接入，支持中英互译、句型解析与英语对话 |

---

## 🗺️ 开发路线图

- [x] **Phase 0 & 0.5：工程底座 + 个人中心与跨端数据互通（已完成）**
  - Flutter Windows / Android 双端工程骨架、`.env` 安全隔离与 `.gitignore`
  - Drift 双数据库架构（含 schema v2 可同步用户库：`sync_id` / UTC `updated_at` / 软删除）与精选预置种子数据
  - `media_kit` 全局 `0.5x–2.0x` 变速引擎、缓慢听力模式与全局迷你播控条
  - 免配置 Edge Neural TTS 本地缓存服务 + DeepSeek API 客户端
  - 个人中心（资料/学习统计/收藏记录/可同步偏好）与 `.azbackup.json` LWW 跨端备份互通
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
- [ ] **Phase 4：学习闭环与双端发版**
  - 学习看板（每日打卡、复习提醒、听力时长统计）
  - Windows 快捷键适配与 GitHub Actions 自动化 Windows + Android 构建发版

---

## 📄 开源协议

本项目基于 [**MIT License**](LICENSE) 开源，欢迎自由使用、修改与二次开发。
