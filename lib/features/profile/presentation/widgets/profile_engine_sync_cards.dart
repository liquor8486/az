import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/audio/az_audio_controller.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/sync/user_sync_engine.dart';
import '../../../../core/tts/az_tts_service.dart';
import '../../../../data/db/database_providers.dart';
import '../../providers/profile_providers.dart';
import 'profile_identity_stats_card.dart';

/// 本机 DeepSeek API 配置面板（严格隔离本机 %APPDATA%\AZ\.env，绝不参与任何同步或导出）
class ProfileLocalAiCard extends ConsumerStatefulWidget {
  const ProfileLocalAiCard({super.key});

  @override
  ConsumerState<ProfileLocalAiCard> createState() => _ProfileLocalAiCardState();
}

class _ProfileLocalAiCardState extends ConsumerState<ProfileLocalAiCard> {
  final _apiKeyCtrl = TextEditingController();
  final _baseUrlCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _baseUrlCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final envAsync = ref.watch(envConfigProvider);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: envAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (e, _) => Text('读取配置失败：$e'),
        data: (env) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AzEyebrow(text: 'LOCAL AI ENGINE · 本机密钥', accentDot: true),
                const Spacer(),
                AzBadge(
                  label: env.hasDeepSeekApiKey
                      ? '已配置 (${env.maskedApiKey})'
                      : '仅存本机 · 绝不同步',
                  tone: env.hasDeepSeekApiKey
                      ? AzBadgeTone.accent
                      : AzBadgeTone.amber,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              Platform.isWindows
                  ? '存储位置：%APPDATA%\\AZ\\.env（用户可写目录，与安装目录完全解耦，绝不写入任何导出备份）'
                  : '存储位置：本机私有配置（绝不写入任何导出备份）',
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: AzTheme.mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyCtrl,
              obscureText: true,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'DEEPSEEK_API_KEY',
                hintText: 'sk-...（仅保存于当前设备）',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _baseUrlCtrl,
                    style: const TextStyle(fontSize: 12.8),
                    decoration: InputDecoration(
                      labelText: 'Base URL',
                      hintText: env.deepSeekBaseUrl,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _modelCtrl,
                    style: const TextStyle(fontSize: 12.8),
                    decoration: InputDecoration(
                      labelText: 'Model',
                      hintText: env.deepSeekModel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AzKeycapButton(
                  variant: AzButtonVariant.primary,
                  icon: Icons.save_outlined,
                  label: '保存到本机',
                  onPressed: () async {
                    await ref
                        .read(envConfigProvider.notifier)
                        .saveOverride(
                          apiKey: _apiKeyCtrl.text,
                          baseUrl: _baseUrlCtrl.text,
                          model: _modelCtrl.text,
                        );
                    _apiKeyCtrl.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('本机 AI 配置已更新（绝不随备份外发）')),
                      );
                    }
                  },
                ),
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.refresh_rounded,
                  label: '重载 .env',
                  onPressed: () => ref.read(envConfigProvider.notifier).reload(),
                ),
                if (env.usingLocalOverride)
                  AzKeycapButton(
                    variant: AzButtonVariant.danger,
                    label: '清除本机 Key',
                    onPressed: () =>
                        ref.read(envConfigProvider.notifier).clearOverride(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 跨端 LWW 备份互通、TTS 音频缓存与软重置面板
class ProfileDataSyncCard extends ConsumerStatefulWidget {
  const ProfileDataSyncCard({super.key, required this.syncMeta});

  final LocalSyncMetaInfo? syncMeta;

  @override
  ConsumerState<ProfileDataSyncCard> createState() =>
      _ProfileDataSyncCardState();
}

class _ProfileDataSyncCardState extends ConsumerState<ProfileDataSyncCard> {
  int _cacheBytes = 0;
  bool _busySync = false;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final size = await ref.read(azTtsServiceProvider).getCacheSizeBytes();
    if (mounted) setState(() => _cacheBytes = size);
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  ThemeMode _parseThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> _exportBackup() async {
    setState(() => _busySync = true);
    try {
      final jsonStr = await ref.read(userSyncEngineProvider).exportBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final fileName =
          'AZ-backup-${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}.azbackup.json';

      final savedUri = await FilePicker.saveFile(
        dialogTitle: '导出 AZ 学习数据备份（不含 API Key）',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (savedUri != null) {
        ref.invalidate(localSyncMetaProvider);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('备份导出成功（不含任何密钥）')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导出失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _busySync = false);
    }
  }

  Future<void> _importBackup() async {
    setState(() => _busySync = true);
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: '选择 AZ 备份文件 (.azbackup.json)',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return;

      final rawJson = utf8.decode(await file.xFile.readAsBytes());
      final engine = ref.read(userSyncEngineProvider);
      final preview = await engine.previewImport(rawJson);

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(
            '确认导入并智能 LWW 合并',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '来源：${preview.sourcePlatform} (${preview.sourceDeviceId})\n'
                  '导出时间：${formatSyncTimestamp(preview.exportedAtMs)}\n'
                  '策略：按 UTC 时间戳新者胜出，绝不覆盖较新的本地记录。',
                  style: const TextStyle(fontSize: 12.5, height: 1.5),
                ),
                const Divider(height: 20),
                Text(
                  '预计：新增 ${preview.totalInserted} 条 · 更新 ${preview.totalUpdated} 条 · 跳过旧记录 ${preview.totalSkipped} 条',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            AzKeycapButton(
              variant: AzButtonVariant.ghost,
              label: '取消',
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            AzKeycapButton(
              variant: AzButtonVariant.primary,
              label: '确认合并',
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      final result = await engine.applyImport(rawJson);
      ref.invalidate(localSyncMetaProvider);
      if (result.profileChanged) {
        final p = await ref.read(userDbProvider).getOrCreateProfile();
        await ref
            .read(themeModeProvider.notifier)
            .setThemeMode(_parseThemeMode(p.themeMode));
        await ref
            .read(azAudioProvider.notifier)
            .applyProfileRates(
              defaultRate: p.defaultPlaybackRate,
              slowRate: p.slowModeRate,
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '合并完成：+${result.totalInserted} / 更新 ${result.totalUpdated}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导入失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _busySync = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AzEyebrow(
                text: 'CROSS-DEVICE SYNC · 跨端备份与存储',
                accentDot: true,
              ),
              Spacer(),
              AzBadge(label: 'SHA-256 校验'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '在 Windows 与 Android 间通过 .azbackup.json 进行事务级 LWW 合并（保留软删除状态，零密钥外发）。',
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AzKeycapButton(
                variant: AzButtonVariant.primary,
                icon: Icons.upload_file_rounded,
                label: '导出备份 (.azbackup.json)',
                loading: _busySync,
                onPressed: _exportBackup,
              ),
              AzKeycapButton(
                variant: AzButtonVariant.secondary,
                icon: Icons.download_for_offline_outlined,
                label: '导入并智能合并',
                loading: _busySync,
                onPressed: _importBackup,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '最近导出：${formatSyncTimestamp(widget.syncMeta?.lastExportAtMs)}  ·  '
            '最近导入：${formatSyncTimestamp(widget.syncMeta?.lastImportAtMs)}',
            style: AzTheme.monoMetricStyle(context, fontSize: 10.8),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          AzSettingRow(
            icon: Icons.storage_rounded,
            title: 'Edge Neural TTS 离线音频缓存',
            subtitle: '本机占用 ${_formatBytes(_cacheBytes)}（加快二次重听响应）',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.secondary,
              label: '清理缓存',
              onPressed: () async {
                await ref.read(azTtsServiceProvider).clearCache();
                await _refreshCacheSize();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已清理本地 TTS 音频缓存')),
                  );
                }
              },
            ),
          ),
          AzSettingRow(
            icon: Icons.restart_alt_rounded,
            iconColor: AzTheme.dangerRed,
            title: '软重置学习记录与收藏',
            subtitle: '写入软删除时间戳以同步多端，不影响预置教材与本机 Key',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.danger,
              label: '清空记录',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text(
                      '确认清空全部学习记录？',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    content: const Text(
                      '将软删除本机全部生词进度、句子收藏与打卡流水（建议先导出备份）。预置词库与 DeepSeek Key 不受影响。',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                    actions: [
                      AzKeycapButton(
                        variant: AzButtonVariant.ghost,
                        label: '取消',
                        onPressed: () => Navigator.of(ctx).pop(false),
                      ),
                      AzKeycapButton(
                        variant: AzButtonVariant.danger,
                        label: '确认清空',
                        onPressed: () => Navigator.of(ctx).pop(true),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref.read(userDbProvider).softResetAllLearningData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已清空本机学习记录')),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
