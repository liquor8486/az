import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/update/app_update_service.dart';
import '../../../data/db/user_db.dart';
import '../../profile/providers/profile_providers.dart';
import 'widgets/about_update_section.dart';
import 'widgets/ai_data_sections.dart';
import 'widgets/appearance_audio_learning_sections.dart';

/// 独立「设置」页（六大标准分组：外观、音频、学习、AI、数据、关于与更新）
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({
    super.key,
    this.initialSection,
    this.autoStartUpdate = false,
  });

  final String? initialSection;
  final bool autoStartUpdate;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static const List<(String id, String label, IconData icon)> _groups = [
    ('appearance', '外观', Icons.palette_outlined),
    ('audio', '音频', Icons.graphic_eq_rounded),
    ('learning', '学习', Icons.flag_outlined),
    ('ai', 'AI', Icons.auto_awesome_outlined),
    ('data', '数据', Icons.sync_alt_rounded),
    ('about', '关于与更新', Icons.system_update_alt_rounded),
  ];

  final Map<String, GlobalKey> _sectionKeys = {
    for (final g in _groups) g.$1: GlobalKey(),
  };

  String _activeGroup = 'appearance';
  bool _handledInitialRouteActions = false;

  void _jumpToSection(String id) {
    setState(() => _activeGroup = id);
    final ctx = _sectionKeys[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: 0.02,
      );
    }
  }

  Future<void> _runInitialActionsIfNeeded() async {
    if (_handledInitialRouteActions) return;
    _handledInitialRouteActions = true;

    final target = widget.initialSection?.trim().toLowerCase();
    if (target != null && _sectionKeys.containsKey(target)) {
      _jumpToSection(target);
    }

    if (widget.autoStartUpdate) {
      final notifier = ref.read(appUpdateProvider.notifier);
      await notifier.checkForUpdates();
      if (mounted && ref.read(appUpdateProvider).hasUpdate) {
        await notifier.downloadAndInstallUpdate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final stats =
        ref.watch(userLearningStatsProvider).asData?.value ??
        UserLearningStats.empty;
    final syncMeta = ref.watch(localSyncMetaProvider).asData?.value;
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;

    return profileAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载设置失败：$e')),
      data: (profile) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _runInitialActionsIfNeeded();
        });

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 780;
                  final contentList = SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          key: _sectionKeys['appearance'],
                          child: SettingsAppearanceSection(profile: profile),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          key: _sectionKeys['audio'],
                          child: SettingsAudioSection(profile: profile),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          key: _sectionKeys['learning'],
                          child: SettingsLearningSection(
                            profile: profile,
                            todayStudySeconds: stats.todayStudySeconds,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          key: _sectionKeys['ai'],
                          child: const SettingsAiSection(),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          key: _sectionKeys['data'],
                          child: SettingsDataSection(syncMeta: syncMeta),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          key: _sectionKeys['about'],
                          child: const SettingsAboutUpdateSection(),
                        ),
                      ],
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 198,
                          child: _buildGroupNavCard(context, hasUpdate),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: contentList),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMobileGroupStrip(context, hasUpdate),
                      const SizedBox(height: 12),
                      Expanded(child: contentList),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupNavCard(BuildContext context, bool hasUpdate) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: AzEyebrow(text: 'SETTINGS · 设置分组'),
          ),
          for (final g in _groups)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: GestureDetector(
                onTap: () => _jumpToSection(g.$1),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8.5,
                    ),
                    decoration: BoxDecoration(
                      color: _activeGroup == g.$1
                          ? AzTheme.brandSoft(context)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.5),
                      border: _activeGroup == g.$1
                          ? Border.all(color: accent.withValues(alpha: 0.35))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          g.$3,
                          size: 15.5,
                          color: _activeGroup == g.$1
                              ? accent
                              : AzTheme.mutedTextColor(context),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            g.$2,
                            style: TextStyle(
                              fontSize: 12.8,
                              fontWeight: _activeGroup == g.$1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _activeGroup == g.$1
                                  ? scheme.onSurface
                                  : AzTheme.secondaryTextColor(context),
                            ),
                          ),
                        ),
                        if (g.$1 == 'about' && hasUpdate)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMobileGroupStrip(BuildContext context, bool hasUpdate) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _groups.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            AzKeycapButton(
              compact: true,
              variant: _activeGroup == _groups[i].$1
                  ? AzButtonVariant.primary
                  : AzButtonVariant.secondary,
              icon: _groups[i].$3,
              label: _groups[i].$1 == 'about' && hasUpdate
                  ? '${_groups[i].$2} ●'
                  : _groups[i].$2,
              onPressed: () => _jumpToSection(_groups[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}
