/// 第二步（后续 Phase）云端自动同步传输层抽象接口。
/// 无论是接入 WebDAV（首选，如坚果云）、GitHub 私有仓库（备选）还是 Supabase，
/// 只需实现本接口，底层 UserSyncEngine 的表结构与 LWW 冲突合并逻辑 100% 复用、零改动。
abstract interface class CloudSyncTransport {
  /// 传输源唯一标识，如 'webdav' | 'github_private' | 'supabase'
  String get providerId;

  /// 面向用户的展示名
  String get displayName;

  /// 测试远端连接与鉴权是否可用
  Future<bool> testConnection();

  /// 下载远端最新快照 JSON（若远端尚无备份则返回 null）
  Future<String?> downloadSnapshot();

  /// 上传合并后的最新快照 JSON（绝不包含任何本机 API Key 或 TTS 缓存）
  Future<void> uploadSnapshot(String backupJson);
}
