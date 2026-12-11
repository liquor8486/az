import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/az_theme.dart';
import '../../core/audio/az_audio_controller.dart';
import '../../core/config/env_config.dart';
import '../../core/tts/az_tts_service.dart';
import '../../core/tts/edge_tts_client.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialFocusTts = false});

  final bool initialFocusTts;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  final _sampleController = TextEditingController(
    text: 'Consistent practice makes English listening clear and natural.',
  );
  String _selectedVoice = 'en-US-JennyNeural';
  bool _isSynthesizing = false;
  String? _lastTtsStatus;

  @override
  void initState() {
    super.initState();
    if (widget.initialFocusTts) {
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _sampleController.dispose();
    super.dispose();
  }

  Future<void> _testSpeak() async {
    final text = _sampleController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isSynthesizing = true;
      _lastTtsStatus = '正在合成真人感语音...';
    });
    try {
      final result = await ref
          .read(azTtsServiceProvider)
          .speak(
            text: text,
            voice: _selectedVoice,
            title: text,
            moduleType: 'home_demo',
          );
      final sourceLabel = switch (result.source) {
        TtsSourceKind.cachedEdge => '命中本地缓存（零流量秒播）',
        TtsSourceKind.liveEdge => 'Edge Neural TTS 实时合成并已缓存',
        TtsSourceKind.offlineSystem => '网络不可用，已切换系统离线语音兜底',
      };
      if (mounted) {
        setState(() => _lastTtsStatus = '$sourceLabel · ${result.voice}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _lastTtsStatus = '朗读失败：$e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSynthesizing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(contentStatsProvider);
    final envAsync = ref.watch(envConfigProvider);
    final audio = ref.watch(azAudioProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.all(24),
        children: [
          // 顶部欢迎头
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.78),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '欢迎来到 AZ 英语学习',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Phase 0 工程底座已就绪：Drift 双库分离 · 预置种子数据 · 0.5x–2.0x 变速与缓慢听力引擎 · Edge Neural TTS 本地缓存',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 双库预置种子数据状态概览
          Text(
            '预置学习内容概览（az_content.db）',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          statsAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (err, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('种子数据初始化失败：$err'),
              ),
            ),
            data: (stats) => _buildModuleGrid(context, stats),
          ),

          const SizedBox(height: 24),

          // Phase 0 真人感 TTS + 缓慢听力试听台
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.graphic_eq_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Edge Neural TTS + 缓慢听力实时测试台',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (audio.isSlowMode)
                        Chip(
                          avatar: const Icon(
                            Icons.hearing_rounded,
                            size: 16,
                            color: AzTheme.slowModeAccent,
                          ),
                          label: Text(
                            '缓慢听力 ${audio.playbackRate.toStringAsFixed(2)}x',
                            style: const TextStyle(
                              color: AzTheme.slowModeAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sampleController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: '输入任意英文单词或句子试听真人感发音',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DropdownButton<String>(
                        value: _selectedVoice,
                        items: EdgeTtsClient.recommendedVoices.entries
                            .map(
                              (e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(e.value),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedVoice = v);
                        },
                      ),
                      FilledButton.icon(
                        onPressed: _isSynthesizing ? null : _testSpeak,
                        icon: _isSynthesizing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.volume_up_rounded),
                        label: const Text('真人感朗读'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(azAudioProvider.notifier).toggleSlowMode(),
                        icon: const Icon(Icons.hearing_rounded),
                        label: Text(
                          audio.isSlowMode ? '恢复常速' : '一键缓慢听力',
                        ),
                      ),
                    ],
                  ),
                  if (_lastTtsStatus != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _lastTtsStatus!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // DeepSeek 本地 .env 安全状态卡片
          envAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (env) => Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: env.hasDeepSeekApiKey
                      ? Colors.green.withValues(alpha: 0.14)
                      : Colors.orange.withValues(alpha: 0.14),
                  child: Icon(
                    env.hasDeepSeekApiKey
                        ? Icons.verified_user_rounded
                        : Icons.vpn_key_outlined,
                    color: env.hasDeepSeekApiKey ? Colors.green : Colors.orange,
                  ),
                ),
                title: Text(
                  env.hasDeepSeekApiKey
                      ? 'DeepSeek API 已就绪（${env.maskedApiKey}）'
                      : 'DeepSeek API Key 尚未填写（本地 .env 安全隔离）',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  env.hasDeepSeekApiKey
                      ? '模型：${env.deepSeekModel} · 来源：${env.usingLocalOverride ? '设备本地设置' : (env.loadedEnvPath ?? '.env')}'
                      : '请在本地 .env 文件填入 DEEPSEEK_API_KEY（已加入 .gitignore，绝不会上传 GitHub）或前往个人中心配置。',
                ),
                trailing: TextButton(
                  onPressed: () => context.go('/profile'),
                  child: const Text('前往个人中心'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleGrid(BuildContext context, ContentStats stats) {
    final cards = [
      (
        '字母与音标',
        '${stats.letterCount} 字母 + ${stats.ipaCount} 国际音标',
        Icons.record_voice_over_rounded,
        '/phonetics',
        'Phase 1',
      ),
      (
        '词性',
        '${stats.posCount} 大核心词性（含 be 动词）',
        Icons.category_rounded,
        '/pos',
        'Phase 1',
      ),
      (
        '语法',
        '${stats.grammarCount} 个主题章节已预置',
        Icons.menu_book_rounded,
        '/grammar',
        'Phase 1',
      ),
      (
        '单词',
        '${stats.wordCount} 个精选趣味记忆词',
        Icons.style_rounded,
        '/vocabulary',
        'Phase 2',
      ),
      (
        '句子翻译',
        'DeepSeek 中英互译 + 朗读',
        Icons.translate_rounded,
        '/translator',
        'Phase 2',
      ),
      (
        '著名演讲',
        '${stats.speechCount} 篇经典双语演讲',
        Icons.campaign_rounded,
        '/speeches',
        'Phase 3',
      ),
      (
        '听力中心',
        '缓慢听力 + 0.5x–2.0x 倍速',
        Icons.headphones_rounded,
        '/listening',
        'Phase 3',
      ),
      (
        '学习博客',
        '${stats.blogCount} 篇英语方法精选',
        Icons.article_rounded,
        '/blog',
        'Phase 3',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : (constraints.maxWidth >= 560 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: crossAxisCount == 1 ? 3.2 : 1.75,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final (title, subtitle, icon, route, phase) = cards[index];
            final theme = Theme.of(context);
            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go(route),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: theme.colorScheme.primary),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              phase,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
