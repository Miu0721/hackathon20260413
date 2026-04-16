import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../models/app_usage.dart';
import '../widgets/common_widgets.dart';

/// ランキングデータプロバイダー（デモデータ → 将来はDynamoDB/AppSyncから取得）
final rankingDataProvider = Provider<List<UserRankingData>>((ref) {
  // TODO: DB接続後は AppSync から他ユーザーのデータをフェッチ
  return _generateDemoRanking();
});

List<UserRankingData> _generateDemoRanking() {
  return const [
    UserRankingData(
      userId: 'user_001',
      displayName: 'サイ太郎',
      weeklyTotalMinutes: 85,
      streakDays: 14,
      efficiencyScore: 92,
    ),
    UserRankingData(
      userId: 'user_002',
      displayName: 'ホーン花子',
      weeklyTotalMinutes: 120,
      streakDays: 10,
      efficiencyScore: 85,
    ),
    UserRankingData(
      userId: 'user_003',
      displayName: '角の助',
      weeklyTotalMinutes: 150,
      streakDays: 7,
      efficiencyScore: 78,
    ),
    UserRankingData(
      userId: 'user_you',
      displayName: 'あなた',
      weeklyTotalMinutes: 180,
      streakDays: 5,
      efficiencyScore: 72,
    ),
    UserRankingData(
      userId: 'user_004',
      displayName: 'リノ次郎',
      weeklyTotalMinutes: 210,
      streakDays: 3,
      efficiencyScore: 65,
    ),
    UserRankingData(
      userId: 'user_005',
      displayName: 'SNS大好き子',
      weeklyTotalMinutes: 320,
      streakDays: 1,
      efficiencyScore: 38,
    ),
    UserRankingData(
      userId: 'user_006',
      displayName: 'スマホの虫',
      weeklyTotalMinutes: 410,
      streakDays: 0,
      efficiencyScore: 22,
    ),
  ];
}

class RankingScreen extends ConsumerWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rankings = ref.watch(rankingDataProvider);
    // 効率スコアでソート（高い順）
    final sorted = List<UserRankingData>.from(rankings)
      ..sort((a, b) => b.efficiencyScore.compareTo(a.efficiencyScore));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Center(
            child: RhinoCharacter(
              size: 80,
              message: 'みんなの頑張りを見てみるサイ🦏',
            ),
          ),
          const SizedBox(height: 20),

          // 上位3名ポディウム
          if (sorted.length >= 3) _buildPodium(context, sorted),
          const SizedBox(height: 20),

          // ランキング種別切替タブ
          _buildRankingSection(
            context,
            title: '🏆 効率スコアランキング',
            subtitle: 'スコアが高いほど上手にSNSを管理できている',
            rankings: sorted,
            valueBuilder: (u) => '${u.efficiencyScore.round()}pt',
            colorBuilder: (u) => u.efficiencyScore >= 80
                ? Colors.green
                : u.efficiencyScore >= 50
                    ? Colors.orange
                    : Colors.red,
          ),
          const SizedBox(height: 16),

          // 使用時間ランキング（少ない順）
          _buildRankingSection(
            context,
            title: '⏱️ 週間使用時間ランキング',
            subtitle: '使用時間が少ないほど上位',
            rankings: List.from(sorted)
              ..sort((a, b) =>
                  a.weeklyTotalMinutes.compareTo(b.weeklyTotalMinutes)),
            valueBuilder: (u) => _formatMinutes(u.weeklyTotalMinutes),
            colorBuilder: (u) => u.weeklyTotalMinutes < 150
                ? Colors.green
                : u.weeklyTotalMinutes < 300
                    ? Colors.orange
                    : Colors.red,
          ),
          const SizedBox(height: 16),

          // ストリークランキング
          _buildRankingSection(
            context,
            title: '🔥 連続達成ランキング',
            subtitle: '連続で目標達成した日数',
            rankings: List.from(sorted)
              ..sort((a, b) => b.streakDays.compareTo(a.streakDays)),
            valueBuilder: (u) => '${u.streakDays}日',
            colorBuilder: (u) => u.streakDays >= 7
                ? Colors.green
                : u.streakDays >= 3
                    ? Colors.orange
                    : Colors.grey,
          ),

          const SizedBox(height: 24),

          // 全体統計
          _buildGlobalStats(context, rankings),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPodium(BuildContext context, List<UserRankingData> sorted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2位
        _podiumItem(context, sorted[1], 2, 80, Colors.grey.shade400),
        const SizedBox(width: 8),
        // 1位
        _podiumItem(context, sorted[0], 1, 110, accentColor),
        const SizedBox(width: 8),
        // 3位
        _podiumItem(context, sorted[2], 3, 60, Colors.brown.shade300),
      ],
    );
  }

  Widget _podiumItem(BuildContext context, UserRankingData user, int rank,
      double height, Color color) {
    final isYou = user.userId == 'user_you';
    final medals = ['', '🥇', '🥈', '🥉'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(medals[rank], style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(
          user.displayName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: isYou ? questColor : null,
          ),
        ),
        Text(
          '${user.efficiencyScore.round()}pt',
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankingSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<UserRankingData> rankings,
    required String Function(UserRankingData) valueBuilder,
    required Color Function(UserRankingData) colorBuilder,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            ...rankings.asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final user = entry.value;
              final isYou = user.userId == 'user_you';
              final color = colorBuilder(user);

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isYou
                      ? questColor.withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isYou
                      ? Border.all(color: questColor.withValues(alpha: 0.4))
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$rank',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: rank <= 3 ? accentColor : stoneGray,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isYou
                          ? questColor.withValues(alpha: 0.2)
                          : secondaryColor.withValues(alpha: 0.2),
                      child: Text(
                        isYou ? '🦏' : user.displayName[0],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        user.displayName,
                        style: TextStyle(
                          fontWeight:
                              isYou ? FontWeight.bold : FontWeight.normal,
                          color: isYou ? questColor : null,
                        ),
                      ),
                    ),
                    Text(
                      valueBuilder(user),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalStats(
      BuildContext context, List<UserRankingData> rankings) {
    final avgScore = rankings.isEmpty
        ? 0.0
        : rankings.map((r) => r.efficiencyScore).reduce((a, b) => a + b) /
            rankings.length;
    final avgMinutes = rankings.isEmpty
        ? 0
        : (rankings.map((r) => r.weeklyTotalMinutes).reduce((a, b) => a + b) /
                rankings.length)
            .round();
    final avgStreak = rankings.isEmpty
        ? 0.0
        : rankings.map((r) => r.streakDays).reduce((a, b) => a + b) /
            rankings.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: magicBlue),
                const SizedBox(width: 8),
                Text(
                  '全ユーザー統計',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: '平均スコア',
                    value: '${avgScore.round()}pt',
                    icon: Icons.star,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    title: '平均使用時間/週',
                    value: _formatMinutes(avgMinutes),
                    icon: Icons.access_time,
                    color: magicBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    title: '平均ストリーク',
                    value: '${avgStreak.toStringAsFixed(1)}日',
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatMinutes(int minutes) {
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return '${h}h${m}m';
    }
    return '${minutes}m';
  }
}
