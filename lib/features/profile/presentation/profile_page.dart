import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../data/db/user_db.dart';
import '../providers/profile_providers.dart';
import 'widgets/profile_identity_stats_card.dart';

/// 「我的」个人中心（苹果式）：浅灰底 + 大标题 + 纯白圆角 22 轻阴影分组卡片
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final stats =
        ref.watch(userLearningStatsProvider).asData?.value ??
        UserLearningStats.empty;
    final syncMeta = ref.watch(localSyncMetaProvider).asData?.value;
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;

    return profileAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载个人中心失败：$e')),
      data: (profile) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 48 : 20,
            isWide ? 34 : 20,
            isWide ? 48 : 20,
            36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('个人中心与学习记录', style: AzTheme.pageKickerStyle(context)),
                  const SizedBox(height: 4),
                  Text(
                    '我的',
                    style: AzTheme.pageTitleStyle(
                      context,
                      fontSize: isWide ? 34 : 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ProfileIdentityBanner(profile: profile, syncMeta: syncMeta),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 780) {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 58,
                                child: ProfileAnalyticsCard(
                                  stats: stats,
                                  dailyGoalMinutes: profile.dailyGoalMinutes,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 42,
                                child: ProfileCollectionsCard(stats: stats),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileAnalyticsCard(
                            stats: stats,
                            dailyGoalMinutes: profile.dailyGoalMinutes,
                          ),
                          const SizedBox(height: 16),
                          ProfileCollectionsCard(stats: stats),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
