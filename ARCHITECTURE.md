# AZ 架构设计文档 (ARCHITECTURE.md)

> 定位：AZ（Windows + Android 跨平台英语学习软件）的核心技术架构准则。所有人类开发者与 AI 编程助手在新增模块或跨层改造前，应遵循本文档与 [`AGENTS.md`](AGENTS.md)。

---

## 一、一句话技术路线

**Flutter 单一代码库（Windows + Android）+ Riverpod 3 / GoRouter 分层 + Drift 双 SQLite 数据库物理隔离 + LWW 同步引擎（`.azbackup.json` → `CloudSyncTransport`）+ `media_kit` 统一变速音频与三层 Edge Neural TTS 缓存。**

---

## 二、总体分层与职责边界

```mermaid
flowchart TD
  UI["UI 层 (lib/features/* + AzAdaptiveShell)"]
  State["状态与路由层 (Riverpod 3 + GoRouter)"]
  Core["核心基础设施层 (lib/core/*)"]
  Data["双数据库持久层 (Drift / SQLite3)"]

  UI --> State
  State --> Core
  State --> Data
  Core --> Data

  subgraph CoreServices["lib/core/*"]
    Audio["AzAudioController (media_kit)"]
    TTS["AzTtsService + EdgeTtsClient + flutter_tts"]
    Sync["UserSyncEngine + CloudSyncTransport"]
    AI["DeepSeekService + EnvConfig"]
    Update["AppUpdateService (GitHub Releases)"]
  end

  subgraph DualDB["双数据库隔离"]
    ContentDB[("az_content.db\n预置/可扩展教学内容")]
    UserDB[("az_user.db v2\n可同步用户学习记录")]
  end
```

| 层级 | 负责什么 | 明确不负责什么 |
| :--- | :--- | :--- |
| **UI 与壳层**（`lib/app/`、`lib/features/`） | 双端自适应布局（Windows `NavigationRail` / Android `NavigationBar` + Drawer）、模块交互视图、全局底部迷你播控条 | 不直接拼 SQL、不直接持有音频播放器实例、不硬编码大段教材内容 |
| **核心服务层**（`lib/core/`） | 统一音频变速播放、三层 TTS 缓存调度、跨端 LWW 导入导出合并、DeepSeek API 封装、本机私密 `.env` 读写、GitHub Releases 更新检查 | 不依赖具体页面 Widget，全部可独立单元测试 |
| **内容库**（`az_content.db`） | 字母/音标、词性、语法、单词、经典演讲、学习博客等只读/可扩展教材数据 | 绝不混入任何用户个人学习进度或配置 |
| **用户库**（`az_user.db` v2） | 个人资料、单词掌握度、翻译句子收藏、学习打卡流水、断点续听、本机 TTS 缓存索引与同步元数据 | 绝不保存明文 `DEEPSEEK_API_KEY` |

---

## 三、双数据库分离设计

### 1. 为什么必须物理隔离？
将 `az_content.db` 与 `az_user.db` 拆分为两个独立 SQLite 文件，带来两个核心收益：
- **词库/教材热升级零风险**：递增 `SeedDataLoader.currentSeedVersion` 或通过 `importContentPackJson(...)` 导入新词书/新演讲时，只更新 `az_content.db`，绝不会覆盖或破坏用户的背词进度与收藏记录。
- **跨端同步边界极度清晰**：同步与导出只面向 `az_user.db` 中的白名单业务表，体积小、结构稳定。

### 2. `az_user.db` Schema v2 面向同步的永久表规范
所有 5 张可同步业务表（`user_profiles`、`user_word_progress`、`sentences`、`user_learning_logs`、`user_progress_states`）均遵循统一字段契约：
- `sync_id`：全局唯一同步键（UUID v4，或确定性自然键——例如单词进度以小写 `word_key` 关联，彻底解耦内容库自增 ID）。
- `updated_at`：UTC 毫秒时间戳，作为跨端冲突裁决的唯一时序基准。
- `deleted_at`：软删除墓碑时间（非空即逻辑删除），防止旧设备同步时已删除数据“复活”。
- `device_id`：最后修改该记录的本机设备标识。

### 3. 严格排除在同步之外的本机私密/缓存数据
- `audio_cache_entries`（TTS 本地音频文件索引）：仅属于本机磁盘缓存，不同步。
- `local_sync_meta`（本机设备 ID、上次导出/导入时间）：仅属于本机状态，不同步。
- `DEEPSEEK_API_KEY`：Windows 存于 `%APPDATA%\AZ\.env`，Android 存于本机 `SharedPreferences`，代码层白名单保证绝不进入备份或云端载荷。

---

## 四、跨端同步引擎架构（两步走）

```mermaid
flowchart LR
  Export["白名单读取 5 张表\n(过滤 Key 与缓存)"] --> Checksum["计算 canonical SHA-256\n生成 .azbackup.json"]
  Checksum --> Transport["第一步: 手动文件互传\n第二步: CloudSyncTransport (WebDAV / GitHub)"]
  Transport --> Verify["校验 SHA-256 与 schema 版本"]
  Verify --> DryRun["Dry-Run 预览\n(新增 / 更新 / 跳过 / 软删除)"]
  DryRun --> Merge["单事务 LWW 合并\n(新 updated_at 胜出 + 软删除传播)"]
```

- **完整性保护**：导入前强制重算载荷的规范化 JSON SHA-256，与文件头 `checksum_sha256` 比对，拒绝任何篡改或损坏文件。
- **确定性冲突裁决（LWW）**：逐条比对远端与本地记录的 `updated_at`（UTC 毫秒），仅当远端时间更新时覆盖本地；若远端带有更新的 `deleted_at`，则传播软删除墓碑。
- **无缝演进云同步**：已预留 [`CloudSyncTransport`](lib/core/sync/cloud_sync_transport.dart) 抽象接口，Phase 4 接入 WebDAV（首选）或 GitHub 私有仓库（备选）时，无需改表、直接复用 `UserSyncEngine`。

---

## 五、统一音频引擎与三层 Edge Neural TTS 缓存

### 1. 全应用唯一音频控制器（`AzAudioController`）
- 底层基于 `media_kit (libmpv)`，Windows 与 Android 行为完全一致。
- 严格保持 `pitch = 1.0` + `rate ∈ [0.5, 2.0]` 实现**变速不变调**。
- 一键切换**缓慢听力模式**（默认 `0.70x`，可调 `0.50x–0.85x`），退出时自动恢复常态倍速；状态通过 Riverpod 同步到全局常驻 `GlobalMiniPlayer`。

### 2. 三层 TTS 调度策略（`AzTtsService`）
1. **L1 本地磁盘缓存命中**：以 `SHA-256(voiceId + normalizedText)` 作为确定性缓存键查询 `audio_cache_entries`；命中则直接交由 `AzAudioController.playFile(...)` 零流量秒播。
2. **L2 微软 Edge Neural TTS 实时合成**：未命中且联网时，通过纯 Dart WebSocket 客户端 `EdgeTtsClient`（含动态 `Sec-MS-GEC` 令牌生成）合成真人感 `.mp3`，落盘并登记索引后再交由 `AzAudioController` 播放。
3. **L3 系统离线 TTS 兜底**：无网络或网络异常时，自动回退 `flutter_tts` 调用系统语音引擎，保障核心发音功能不中断。

---

## 六、本机安全配置与更新检查

- **配置路径分层（`EnvConfig`）**：
  - Windows 优先读写用户可写路径 `%APPDATA%\AZ\.env`，绝不向安装目录写入文件；同时向下兼容源码调试目录与便携版 `az.exe` 同级目录 `.env`。
  - Android 写入设备本地 `SharedPreferences`。
  - 界面与日志中统一使用 `maskedApiKey` 脱敏展示。
- **应用内检查更新（`AppUpdateService`）**：
  - 启动时异步静默请求 GitHub Releases `/releases/latest`（8 秒超时、失败静默忽略、跳过 draft 与 prerelease）。
  - 按语义版本号比较，检测到新版时按当前平台自动匹配 `AZ-Setup-x64.exe`（Windows）或 `AZ-android.apk`（Android），并在导航栏「个人中心」角标与版本卡片提示下载。

---

## 七、质量与发版门禁

所有发版均通过 `tools/` 自动化流水线与 `.github/workflows/` 门禁把关：
1. `flutter analyze`（0 issues）与 `flutter test` 全量通过。
2. `tools/release-package-check.ps1`：校验四件套、`SHA256SUMS.txt`、0 密钥/开发垃圾泄露、核心运行时 DLL 与种子资源齐全、PE 版本元数据匹配。
3. `tools/installer-lifecycle-check.ps1`：独立临时 AppId 隔离测试（不干扰本机已装版本），实测含中文与空格路径的安装、桌面启动、覆盖升级与 0 残留卸载。
