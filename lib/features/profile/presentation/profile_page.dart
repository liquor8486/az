import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/user_db.dart';
import '../providers/profile_providers.dart';
import 'widgets/profile_engine_sync_cards.dart';
import 'widgets/profile_identity_stats_card.dart';
import 'widgets/profile_preferences_card.dart';
import 'widgets/update_check_card.dart';

/// 模块化旗舰个人中心（拆分为 4 个高内聚子组件，单文件 < 120 行）
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final stats =
        ref.watch(userLearningStatsProvider).asData?.value ??
        UserLearningStats.empty;
    final syncMeta = ref.watch(localSyncMetaProvider).asData?.value;

    return profileAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载个人中心失败：$e')),
      data: (profile) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileIdentityBanner(profile: profile, syncMeta: syncMeta),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 820) {
                        return Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 58,
                                    child: ProfileAnalyticsCard(
                                      stats: stats,
                                      dailyGoalMinutes:
                                          profile.dailyGoalMinutes,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    flex: 42,
                                    child: ProfileCollectionsCard(stats: stats),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      ProfilePreferencesCard(profile: profile),
                                      const SizedBox(height: 14),
                                      const ProfileLocalAiCard(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    children: [
                                      ProfileDataSyncCard(syncMeta: syncMeta),
                                      const SizedBox(height: 14),
                                      const UpdateCheckCard(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileAnalyticsCard(
                            stats: stats,
                            dailyGoalMinutes: profile.dailyGoalMinutes,
                          ),
                          const SizedBox(height: 14),
                          ProfileCollectionsCard(stats: stats),
                          const SizedBox(height: 14),
                          ProfilePreferencesCard(profile: profile),
                          const SizedBox(height: 14),
                          const ProfileLocalAiCard(),
                          const SizedBox(height: 14),
                          ProfileDataSyncCard(syncMeta: syncMeta),
                          const SizedBox(height: 14),
                          const UpdateCheckCard(),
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
