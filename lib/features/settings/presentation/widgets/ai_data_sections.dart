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
import '../../../profile/presentation/widgets/profile_identity_stats_card.dart';
import '../../../profile/providers/profile_providers.dart';

/// 设置分组 4：AI 接口（本机配置，支持火山方舟 / OpenAI 兼容格式）
class SettingsAiSection extends ConsumerStatefulWidget {
  const SettingsAiSection({super.key});

  @override
  ConsumerState<SettingsAiSection> createState() => _SettingsAiSectionState();
}

class _SettingsAiSectionState extends ConsumerState<SettingsAiSection> {
  final _apiKeyCtrl = TextEditingController();
  final _baseUrlCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _visionModelCtrl = TextEditingController();

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _baseUrlCtrl.dispose();
    _modelCtrl.dispose();
    _visionModelCtrl.dispose();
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
        error: (e, _) => Text('读取本机 AI 配置失败：$e'),
        data: (env) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AzEyebrow(
                  text: 'AI 接口（本机配置）',
                  accentDot: true,
                ),
                const Spacer(),
                AzBadge(
                  label: env.hasDeepSeekApiKey
                      ? '已配置 (${env.maskedApiKey})'
                      : '未配置 · 仅存本机',
                  tone: env.hasDeepSeekApiKey
                      ? AzBadgeTone.accent
                      : AzBadgeTone.amber,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '当前接口：${env.deepSeekBaseUrl}\n'
              '文本模型：${env.deepSeekModel}  ·  视觉模型：${env.deepSeekVisionModel}\n'
              '${Platform.isWindows ? '保存路径：%APPDATA%\\AZ\\.env（用户可写目录，无需修改安装目录）' : '保存方式：本机应用私有存储'}；'
              '仅存本机，导出备份与同步绝不包含此 Key。',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AzTheme.mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyCtrl,
              obscureText: true,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: Platform.isWindows
                    ? 'AI 接口 API Key（写入 %APPDATA%\\AZ\\.env）'
                    : '本机 AI 接口 API Key（仅存本机）',
                hintText: '火山方舟或 OpenAI 兼容平台 API Key',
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
                      labelText: 'AI 接口 Base URL（可选）',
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
                      labelText: '文本模型 ID（可选）',
                      hintText: env.deepSeekModel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _visionModelCtrl,
              style: const TextStyle(fontSize: 12.8),
              decoration: InputDecoration(
                labelText:
                    '视觉模型 ID（拍照识词专用，默认 ${EnvConfig.defaultDeepSeekVisionModel}）',
                hintText: env.deepSeekVisionModel,
              ),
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
                          visionModel: _visionModelCtrl.text,
                        );
                    _apiKeyCtrl.clear();
                    _visionModelCtrl.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            Platform.isWindows
                                ? '已保存到 ${env.userEnvPath ?? r'%APPDATA%\AZ\.env'}（绝不会进入备份文件或代码仓库）'
                                : '已保存到本机配置（绝不会进入备份文件或代码仓库）',
                          ),
                        ),
                      );
                    }
                  },
                ),
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.refresh_rounded,
                  label: '重新读取 .env',
                  onPressed: () =>
                      ref.read(envConfigProvider.notifier).reload(),
                ),
                if (env.usingLocalOverride)
                  AzKeycapButton(
                    variant: AzButtonVariant.danger,
                    label: Platform.isWindows ? '清除本机 Key' : '清除本机覆盖',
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

/// 设置分组 5：数据（跨端备份导出/导入、清 TTS 缓存、清空学习记录）
class SettingsDataSection extends ConsumerStatefulWidget {
  const SettingsDataSection({super.key, required this.syncMeta});

  final LocalSyncMetaInfo? syncMeta;

  @override
  ConsumerState<SettingsDataSection> createState() =>
      _SettingsDataSectionState();
}

class _SettingsDataSectionState extends ConsumerState<SettingsDataSection> {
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

  Widget _mergePreviewRow(String label, TableMergeStats stats) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12.5)),
          ),
          Text(
            '+${stats.inserted} / 更新 ${stats.updated} / 跳过 ${stats.skipped}',
            style: AzTheme.monoMetricStyle(
              context,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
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
        dialogTitle: '保存 AZ 学习数据备份（不含任何 API Key）',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (savedUri != null) {
        final displayPath = savedUri.scheme == 'file'
            ? savedUri.toFilePath()
            : savedUri.toString();
        ref.invalidate(localSyncMetaProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('导出成功（不含 API Key）：$displayPath')),
          );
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
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '来源设备：${preview.sourcePlatform} (${preview.sourceDeviceId})\n'
                  '导出时间：${formatSyncTimestamp(preview.exportedAtMs)}\n'
                  '合并策略：按 UTC 时间戳（新者胜出），绝不覆盖较新的本地记录，绝不修改本机 DeepSeek Key。',
                  style: const TextStyle(fontSize: 12.2, height: 1.5),
                ),
                const SizedBox(height: 12),
                _mergePreviewRow('个人资料与偏好', preview.profileStats),
                _mergePreviewRow('单词掌握进度', preview.wordProgressStats),
                _mergePreviewRow('句子翻译与收藏', preview.sentenceStats),
                _mergePreviewRow('学习打卡流水', preview.learningLogStats),
                _mergePreviewRow('阅读/续听进度', preview.progressStateStats),
                const Divider(height: 18),
                Text(
                  '合计：新增 ${preview.totalInserted} 条 · 更新 ${preview.totalUpdated} 条 · 保留本地 ${preview.totalSkipped} 条',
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
              '合并完成：新增 ${result.totalInserted} 条、更新 ${result.totalUpdated} 条、跳过旧记录 ${result.totalSkipped} 条',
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
                text: '数据与备份',
                accentDot: true,
              ),
              Spacer(),
              AzBadge(label: 'SHA-256 校验 · LWW 合并'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '第一步：通过 .azbackup.json 备份文件在 Windows 与 Android 之间自由导入合并（按 UTC 时间戳新者胜出，保留软删除，绝不含 API Key）。',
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
                label: '导出学习备份 (.azbackup.json)',
                loading: _busySync,
                onPressed: _exportBackup,
              ),
              AzKeycapButton(
                variant: AzButtonVariant.secondary,
                icon: Icons.download_for_offline_outlined,
                label: '导入备份并智能合并',
                loading: _busySync,
                onPressed: _importBackup,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '最近导出：${formatSyncTimestamp(widget.syncMeta?.lastExportAtMs)}  ·  '
            '最近导入：${formatSyncTimestamp(widget.syncMeta?.lastImportAtMs)}',
            style: AzTheme.monoMetricStyle(context, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AzTheme.subtleBorderColor(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_outlined,
                  size: 16,
                  color: AzTheme.mutedTextColor(context),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '第二步云端自动同步（WebDAV 首选 / GitHub 私有仓库备选）接口已预留，开启后将直接复用当前合并引擎。',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AzTheme.secondaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          AzSettingRow(
            icon: Icons.storage_rounded,
            title: 'Edge Neural TTS 本地音频缓存',
            subtitle: '当前本机占用：${_formatBytes(_cacheBytes)}（不参与导出同步）',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.secondary,
              icon: Icons.delete_outline_rounded,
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
            title: '清空学习记录与收藏',
            subtitle: '采用软删除标记保障多端同步一致；不影响预置词库与本机 .env 配置',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.danger,
              label: '清空数据',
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
                      '将软删除本机全部生词进度、句子收藏、学习打卡与阅读进度（建议先导出备份）。此操作不会删除预置教材与 DeepSeek Key。',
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
