import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/az_theme.dart';
import '../../core/audio/az_audio_controller.dart';
import '../../core/config/env_config.dart';
import '../../core/tts/az_tts_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();
  int _cacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final audio = ref.watch(azAudioProvider);
    final envAsync = ref.watch(envConfigProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '应用设置',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),

          // 外观主题
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '外观主题',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('跟随系统'),
                        icon: Icon(Icons.brightness_auto_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('浅色'),
                        icon: Icon(Icons.light_mode_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('深色'),
                        icon: Icon(Icons.dark_mode_rounded),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (set) => ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(set.first),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 音频与缓慢听力默认设置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '缓慢听力默认倍速',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '当前缓慢听力模式默认倍速：${audio.slowModeRate.toStringAsFixed(2)}x（所有音频均支持 0.5x–2.0x 变速不变调）',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Slider(
                    value: audio.slowModeRate,
                    min: 0.50,
                    max: 0.85,
                    divisions: 7,
                    label: '${audio.slowModeRate.toStringAsFixed(2)}x',
                    onChanged: (v) =>
                        ref.read(azAudioProvider.notifier).setSlowModeRate(v),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.storage_rounded),
                    title: const Text('Edge Neural TTS 本地音频缓存'),
                    subtitle: Text('当前占用：${_formatBytes(_cacheBytes)}'),
                    trailing: OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(azTtsServiceProvider).clearCache();
                        await _refreshCacheSize();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('已清理本地 TTS 音频缓存')),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('清理缓存'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // DeepSeek 本地私密配置（.env 或移动端本地覆盖）
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: envAsync.when(
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('读取配置失败：$e'),
                data: (env) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'DeepSeek API 本地配置',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () =>
                              ref.read(envConfigProvider.notifier).reload(),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('重新读取 .env'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '当前状态：${env.hasDeepSeekApiKey ? '已配置 (${env.maskedApiKey})' : '未配置'}'
                      ' · 模型：${env.deepSeekModel}\n'
                      '桌面端推荐直接编辑项目根目录 .env（已被 .gitignore 忽略）；移动端可在此处保存至设备本地存储。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: '本地覆盖 DEEPSEEK_API_KEY（仅存本机，不上传）',
                        hintText: 'sk-...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _baseUrlController,
                            decoration: InputDecoration(
                              labelText: 'Base URL（可选）',
                              hintText: env.deepSeekBaseUrl,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _modelController,
                            decoration: InputDecoration(
                              labelText: 'Model（可选）',
                              hintText: env.deepSeekModel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        FilledButton(
                          onPressed: () async {
                            await ref
                                .read(envConfigProvider.notifier)
                                .saveOverride(
                                  apiKey: _apiKeyController.text,
                                  baseUrl: _baseUrlController.text,
                                  model: _modelController.text,
                                );
                            _apiKeyController.clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('已保存到本机配置（绝不会写入代码仓库）'),
                                ),
                              );
                            }
                          },
                          child: const Text('保存到本机'),
                        ),
                        if (env.usingLocalOverride)
                          OutlinedButton(
                            onPressed: () async {
                              await ref
                                  .read(envConfigProvider.notifier)
                                  .clearOverride();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('已清除本机覆盖，回退读取 .env'),
                                  ),
                                );
                              }
                            },
                            child: const Text('清除本机覆盖'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
