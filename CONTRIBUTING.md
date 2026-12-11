# 贡献指南 (Contributing)

感谢你关注并愿意参与 **AZ** 的开发！无论你是提交 Bug 反馈、补充英语学习内容包、优化界面交互，还是贡献新模块代码，都非常欢迎。

在开始编码前，建议一并阅读 [`AGENTS.md`](AGENTS.md)（架构约定与公共底座说明）和 [`PROGRESS.md`](PROGRESS.md)（当前开发进度与路线图）。

---

## 1. 开发环境准备

### 基础环境
- **Flutter SDK**：`>= 3.24`（当前基线为 Flutter `3.50.2` / Dart `3.14.2`）
- **Git**：项目克隆路径建议使用**纯英文、无空格目录**（例如 `D:\T3code\az`），避免 CMake 或 Gradle 在 Windows 中文路径下异常。

### 平台工具链（按需安装）
- **Windows 桌面端**：
  - Visual Studio 2022（勾选「使用 C++ 的桌面开发」工作负载）
  - 开启 Windows「开发人员模式」（供 Flutter 插件创建符号链接）
  - `nuget.exe` 已加入 `PATH`（`flutter_tts` Windows 构建依赖）
- **Android 移动端**：
  - JDK 17 或 JDK 21（推荐 Temurin LTS）
  - Android SDK（含 `platform-tools`、Android 36 Platform 与 Build-Tools；可直接通过 Android Studio 或轻量级 Command-Line Tools 安装）

### 本地启动步骤

```bash
# 1. Fork 仓库并克隆到本地
git clone https://github.com/<your-username>/az.git
cd az

# 2. 准备本地环境变量模板（可选，仅使用 DeepSeek 翻译/对话时需要）
cp .env.example .env

# 3. 安装依赖并生成 Drift 数据库代码
flutter pub get
dart run build_runner build

# 4. 运行调试
flutter run -d windows
# 或
flutter run -d android
```

---

## 2. 项目结构与开发规范

- **Feature-First 分模块目录**：业务功能统一放在 `lib/features/<module>/` 下，按 `providers/` 与 `presentation/` 组织；完成后替换 `lib/app/router.dart` 中对应模块的占位页。
- **UI 组件库约定**：Flutter 3.50+ 请统一使用 `import 'package:material_ui/material_ui.dart';`，不要使用已弃用的 `package:flutter/material.dart`。
- **状态管理**：使用 Riverpod 3 现代写法（`Notifier` / `AsyncNotifier` / `Provider` / `FutureProvider`），避免旧版 `StateProvider` / `StateNotifierProvider`。
- **复用公共底座（严禁重复造轮子）**：
  - 所有语音朗读与音频播放统一通过 `AzTtsService` / `AzAudioController` 调度，确保自动继承 `0.5x–2.0x` 变速不变调、缓慢听力模式与全局底部迷你播控条。
  - 所有用户数据读写通过 `UserDatabase`（`az_user.db` v2）的同步感知方法完成，维护 `syncId`、`updatedAt`（UTC 毫秒）、软删除 `deletedAt` 与 `deviceId`。
  - 新增教学内容优先放入 `assets/seed/*.json` 或通过 JSON 内容包导入，不要在 Widget 中硬编码大段教材文本。
- **双端自适应布局**：所有页面需同时兼容 Windows 宽屏（`>= 880px`）与 Android 手机窄屏（`< 880px`）。

---

## 3. 安全红线（必读）

> [!CAUTION]
> - **绝不提交任何真实 API Key 或本地配置文件**（`.env`、密钥文件、`*.db`、`tts_cache/` 均已写入 `.gitignore`）。
> - **绝不将 `.env` 加入 `pubspec.yaml` 的 `assets:`**，避免被打包进安装包泄露。
> - **绝不将 `DEEPSEEK_API_KEY` 或 `audio_cache_entries` 纳入导出备份或云同步白名单**。
> - **不要提交构建与打包产物**（`build/`、`dist/`、`releases/`、`*.exe`、`*.apk`、`*.zip`）。

---

## 4. 提交规范（Conventional Commits）

Commit 信息请遵循 `<type>: <简明描述>` 格式（可选范围 `<type>(<scope>): <描述>`）：

| Type | 用途说明 | 示例 |
| :--- | :--- | :--- |
| `feat` | 新增功能或业务模块 | `feat(phonetics): add interactive IPA cards and audio playback` |
| `fix` | 修复 Bug | `fix(sync): handle empty backup payload safely` |
| `docs` | 文档更新（README、CHANGELOG、PROGRESS 等） | `docs: update README with latest release download links` |
| `refactor` | 代码重构（无行为变更） | `refactor(audio): simplify slow listening rate toggle` |
| `test` | 新增或完善测试 | `test(sync): add LWW conflict resolution edge cases` |
| `chore` | 工程配置、依赖维护、脚本清理等 | `chore: update .gitignore for local release artifacts` |

---

## 5. 提交 PR 前的检查清单

在发起 Pull Request 前，请确保在本地完成以下验证：

```bash
# 如修改了 Drift 表结构，先重新生成 *.g.dart
dart run build_runner build --delete-conflicting-outputs

# 1. 静态代码分析（必须 0 issues）
flutter analyze

# 2. 单元测试（必须全部通过）
flutter test

# 3. 确认未误纳入私密文件或打包产物
git ls-files .env
git status
```

- **文档与发版同步**：
  - 每完成一个 Phase 或重要功能里程碑，同步更新 [`PROGRESS.md`](PROGRESS.md)。
  - 每次准备发版时，同步将变更记录补充至 [`CHANGELOG.md`](CHANGELOG.md)，并通过 `tools/` 自动化脚本构建、验收并上传 **4 个固定命名的 Release 附件**（不含版本号，保证 README `latest` 直链长期稳定）：
    1. `AZ-Setup-x64.exe`（Windows 简体中文/英文自动适配安装包，基于 Inno Setup 6）
    2. `AZ-windows-x64.zip`（Windows 便携版压缩包）
    3. `AZ-android.apk`（Android 发布版 APK）
    4. `SHA256SUMS.txt`（上述 3 个产物的 SHA-256 校验文件）

```powershell
# 一键构建 + 打包安全/完整性门禁 + 中文路径安装/升级/卸载全生命周期验收
powershell -ExecutionPolicy Bypass -File tools\build-release.ps1 -Version 0.1.0 -BuildNumber 1
powershell -ExecutionPolicy Bypass -File tools\release-package-check.ps1 -ExpectedVersion 0.1.0
powershell -ExecutionPolicy Bypass -File tools\installer-lifecycle-check.ps1 -ExpectedVersion 0.1.0
```
- **PR 描述建议**：简要说明变更动机、涉及的平台（Windows / Android）、测试结果，以及（如有 UI 变动）附上双端效果截图。

---

## 6. 问题反馈与建议

如果你发现了 Bug 或有新功能想法，欢迎通过 [**GitHub Issues**](https://github.com/liquor8486/az/issues) 提交：
- **Bug 反馈**：请附带操作系统/设备型号、版本号、复现步骤与错误日志。
- **内容扩充建议**：欢迎提出希望补充的音标细节、语法主题、趣味词库或经典演讲篇目。
