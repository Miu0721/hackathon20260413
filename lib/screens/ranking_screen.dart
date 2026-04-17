import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../constants/rhino_assets.dart';
import '../models/app_usage.dart';
import '../widgets/common_widgets.dart';

// ---------------------------------------------------------------------------
// データプロバイダー
// ---------------------------------------------------------------------------

final rankingDataProvider = Provider<List<UserRankingData>>((ref) {
  return _generateDemoRanking();
});

List<UserRankingData> _generateDemoRanking() {
  return const [
    UserRankingData(userId: 'user_001', displayName: 'サイ太郎', weeklyTotalMinutes: 85, streakDays: 14, efficiencyScore: 92.4),
    UserRankingData(userId: 'user_002', displayName: 'ホーン花子', weeklyTotalMinutes: 120, streakDays: 10, efficiencyScore: 85.1),
    UserRankingData(userId: 'user_003', displayName: '角の助', weeklyTotalMinutes: 150, streakDays: 7, efficiencyScore: 78.8),
    UserRankingData(userId: 'user_you', displayName: 'あなた', weeklyTotalMinutes: 180, streakDays: 5, efficiencyScore: 72.3),
    UserRankingData(userId: 'user_004', displayName: 'リノ次郎', weeklyTotalMinutes: 210, streakDays: 3, efficiencyScore: 65.0),
    UserRankingData(userId: 'user_005', displayName: 'SNS大好き子', weeklyTotalMinutes: 275, streakDays: 2, efficiencyScore: 51.7),
    UserRankingData(userId: 'user_006', displayName: 'まったり勢', weeklyTotalMinutes: 290, streakDays: 1, efficiencyScore: 44.2),
    UserRankingData(userId: 'user_007', displayName: 'タイムイーター', weeklyTotalMinutes: 320, streakDays: 1, efficiencyScore: 38.5),
    UserRankingData(userId: 'user_008', displayName: 'ながらスマホ', weeklyTotalMinutes: 365, streakDays: 0, efficiencyScore: 30.9),
    UserRankingData(userId: 'user_009', displayName: 'エンドレス太郎', weeklyTotalMinutes: 390, streakDays: 0, efficiencyScore: 25.3),
    UserRankingData(userId: 'user_010', displayName: '通知の奴隷', weeklyTotalMinutes: 410, streakDays: 0, efficiencyScore: 22.1),
    UserRankingData(userId: 'user_011', displayName: 'スマホの虫', weeklyTotalMinutes: 450, streakDays: 0, efficiencyScore: 15.6),
  ];
}

// ---------------------------------------------------------------------------
// 表示件数上限
// ---------------------------------------------------------------------------
const _maxVisibleRows = 10;

// ---------------------------------------------------------------------------
// タブ定義
// ---------------------------------------------------------------------------
class _RankingTab {
  final String label;
  final IconData icon;
  final String subtitle;
  final List<UserRankingData> Function(List<UserRankingData>) sorter;
  final String Function(UserRankingData) valueBuilder;
  final Color Function(UserRankingData) colorBuilder;

  const _RankingTab({
    required this.label,
    required this.icon,
    required this.subtitle,
    required this.sorter,
    required this.valueBuilder,
    required this.colorBuilder,
  });
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen> {
  int _selectedIndex = 0;

  late final List<_RankingTab> _tabs = [
    _RankingTab(
      label: 'スコア',
      icon: Icons.emoji_events,
      subtitle: 'スコアが高いほど SNS を上手に管理できています',
      sorter: (list) => List.from(list)
        ..sort((a, b) => b.efficiencyScore.compareTo(a.efficiencyScore)),
      valueBuilder: (u) => '${u.efficiencyScore.toStringAsFixed(1)}点',
      colorBuilder: (u) => u.efficiencyScore >= 80
          ? Colors.green
          : u.efficiencyScore >= 50
              ? Colors.orange
              : Colors.red,
    ),
    _RankingTab(
      label: '使用時間',
      icon: Icons.access_time,
      subtitle: '今週の使用時間が少ない人ほど上位です',
      sorter: (list) => List.from(list)
        ..sort((a, b) => a.weeklyTotalMinutes.compareTo(b.weeklyTotalMinutes)),
      valueBuilder: (u) => _formatMinutes(u.weeklyTotalMinutes),
      colorBuilder: (u) => u.weeklyTotalMinutes < 150
          ? Colors.green
          : u.weeklyTotalMinutes < 300
              ? Colors.orange
              : Colors.red,
    ),
    _RankingTab(
      label: '連続達成',
      icon: Icons.local_fire_department,
      subtitle: '目標を連続で達成した日数のランキングです',
      sorter: (list) => List.from(list)
        ..sort((a, b) => b.streakDays.compareTo(a.streakDays)),
      valueBuilder: (u) => '${u.streakDays}日',
      colorBuilder: (u) => u.streakDays >= 7
          ? Colors.green
          : u.streakDays >= 3
              ? Colors.orange
              : Colors.grey,
    ),
  ];

  // -------------------------------------------------------------------
  // build
  // -------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final rankings = ref.watch(rankingDataProvider);
    final tab = _tabs[_selectedIndex];
    final sorted = tab.sorter(rankings);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ヘッダー: 闘争心のあるサイ
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ランキング',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'みんなと競い合うサイ！負けないサイ！',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
              ),
              RhinoCharacter(
                size: 80,
                imagePath: RhinoAssets.fighter,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // タブ切り替え
          _buildSegmentControl(context),
          const SizedBox(height: 20),

          // 表彰台
          if (sorted.length >= 3) _buildPodium(context, sorted, tab),
          const SizedBox(height: 16),

          // 4 位以降リスト（上位 + 自分）
          if (sorted.length > 3) _buildRankingList(context, sorted, tab),
          const SizedBox(height: 16),

          // みんなの平均
          _buildGlobalStats(context, rankings),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // セグメントコントロール
  // -------------------------------------------------------------------
  Widget _buildSegmentControl(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: _tabs.asMap().entries.map((entry) {
          final i = entry.key;
          final tab = entry.value;
          final isSelected = i == _selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [BoxShadow(color: primaryColor.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tab.icon, size: 16, color: isSelected ? Colors.white : stoneGray),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.white : stoneGray,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // -------------------------------------------------------------------
  // 表彰台（1〜3 位）
  // -------------------------------------------------------------------
  Widget _buildPodium(
      BuildContext context, List<UserRankingData> sorted, _RankingTab tab) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _podiumCard(context, sorted[1], 2, tab)),
          const SizedBox(width: 6),
          Expanded(child: _podiumCard(context, sorted[0], 1, tab)),
          const SizedBox(width: 6),
          Expanded(child: _podiumCard(context, sorted[2], 3, tab)),
        ],
      ),
    );
  }

  Widget _podiumCard(
      BuildContext context, UserRankingData user, int rank, _RankingTab tab) {
    final isYou = user.userId == 'user_you';

    // 1 位を大きく・派手に、2/3 位を一段下げる
    final double avatarRadius = rank == 1 ? 30 : 22;
    final double nameFontSize = rank == 1 ? 14 : 12;
    final double valueFontSize = rank == 1 ? 16 : 13;
    final double barHeight = rank == 1 ? 56 : (rank == 2 ? 40 : 28);
    final Color barColor = rank == 1
        ? const Color(0xFFFFD700) // gold
        : rank == 2
            ? const Color(0xFFC0C0C0) // silver
            : const Color(0xFFCD7F32); // bronze
    final medals = ['', '🥇', '🥈', '🥉'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // メダル
        Text(medals[rank], style: TextStyle(fontSize: rank == 1 ? 32 : 24)),
        const SizedBox(height: 4),

        // アバター（1 位は王冠付き）
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: barColor, width: rank == 1 ? 3 : 2),
                boxShadow: rank == 1
                    ? [BoxShadow(color: barColor.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 2)]
                    : null,
              ),
              child: CircleAvatar(
                radius: avatarRadius,
                backgroundColor: isYou
                    ? questColor.withValues(alpha: 0.2)
                    : secondaryColor.withValues(alpha: 0.15),
                child: Text(
                  isYou ? '🦏' : user.displayName[0],
                  style: TextStyle(fontSize: avatarRadius * 0.8),
                ),
              ),
            ),
            if (rank == 1)
              Positioned(
                top: -12,
                left: 0,
                right: 0,
                child: Center(child: Text('👑', style: TextStyle(fontSize: avatarRadius * 0.7))),
              ),
          ],
        ),
        const SizedBox(height: 6),

        // 名前
        Text(
          user.displayName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: nameFontSize,
            color: isYou ? questColor : null,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        // スコア値
        Text(
          tab.valueBuilder(user),
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: FontWeight.bold,
            color: tab.colorBuilder(user),
          ),
        ),
        const SizedBox(height: 6),

        // 台座バー
        Container(
          width: double.infinity,
          height: barHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [barColor, barColor.withValues(alpha: 0.5)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: rank == 1 ? 22 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // 4 位以降のリスト（上位 N 名 + 自分の順位を保証）
  // -------------------------------------------------------------------
  Widget _buildRankingList(
      BuildContext context, List<UserRankingData> sorted, _RankingTab tab) {
    // 4 位以降（表彰台の 3 名を除く）
    final remaining = sorted.sublist(3);
    final youIndex = remaining.indexWhere((u) => u.userId == 'user_you');
    // 表示上限（表彰台を除いた枠数）
    final showCount = _maxVisibleRows - 3;

    // 表示行を決定
    final List<_RankRow> rows = [];

    if (remaining.length <= showCount) {
      // 全員表示可能
      for (var i = 0; i < remaining.length; i++) {
        rows.add(_RankRow(rank: i + 4, user: remaining[i]));
      }
    } else {
      // 上位 showCount 名
      for (var i = 0; i < showCount; i++) {
        rows.add(_RankRow(rank: i + 4, user: remaining[i]));
      }
      // 「あなた」が表示範囲外なら省略行＋自分を追加
      if (youIndex >= showCount) {
        rows.add(const _RankRow(rank: -1, user: null)); // 省略
        rows.add(_RankRow(rank: youIndex + 4, user: remaining[youIndex]));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(tab.subtitle, style: Theme.of(context).textTheme.bodySmall),
            ),
            ...rows.map((row) {
              if (row.user == null) return _buildEllipsisRow();
              return _buildUserRow(context, row.rank, row.user!, tab);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEllipsisRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text('・・・', style: TextStyle(color: stoneGray, fontSize: 16, letterSpacing: 4)),
      ),
    );
  }

  Widget _buildUserRow(
      BuildContext context, int rank, UserRankingData user, _RankingTab tab) {
    final isYou = user.userId == 'user_you';
    final color = tab.colorBuilder(user);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isYou ? questColor.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isYou ? Border.all(color: questColor.withValues(alpha: 0.5), width: 1.5) : null,
      ),
      child: Row(
        children: [
          // 順位
          SizedBox(
            width: 32,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: rank <= 3 ? accentColor : stoneGray,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // アバター
          CircleAvatar(
            radius: 16,
            backgroundColor: isYou
                ? questColor.withValues(alpha: 0.2)
                : secondaryColor.withValues(alpha: 0.15),
            child: Text(
              isYou ? '🦏' : user.displayName[0],
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          // 名前
          Expanded(
            child: Text(
              isYou ? '${user.displayName}（あなた）' : user.displayName,
              style: TextStyle(
                fontWeight: isYou ? FontWeight.bold : FontWeight.normal,
                color: isYou ? questColor : null,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // 値
          Text(
            tab.valueBuilder(user),
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // みんなの平均
  // -------------------------------------------------------------------
  Widget _buildGlobalStats(BuildContext context, List<UserRankingData> rankings) {
    final avgScore = rankings.isEmpty
        ? 0.0
        : rankings.map((r) => r.efficiencyScore).reduce((a, b) => a + b) / rankings.length;
    final avgMinutes = rankings.isEmpty
        ? 0
        : (rankings.map((r) => r.weeklyTotalMinutes).reduce((a, b) => a + b) / rankings.length).round();
    final avgStreak = rankings.isEmpty
        ? 0.0
        : rankings.map((r) => r.streakDays).reduce((a, b) => a + b) / rankings.length;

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
                  'みんなの平均',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(title: 'スコア', value: '${avgScore.toStringAsFixed(1)}点', icon: Icons.star, color: accentColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(title: '週の使用時間', value: _formatMinutes(avgMinutes), icon: Icons.access_time, color: magicBlue),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(title: '連続達成', value: '${avgStreak.toStringAsFixed(1)}日', icon: Icons.local_fire_department, color: Colors.orange),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // ユーティリティ
  // -------------------------------------------------------------------
  static String _formatMinutes(int minutes) {
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return '$h時間$m分';
    }
    return '$minutes分';
  }
}

/// リスト行データ（user == null は省略行）
class _RankRow {
  final int rank;
  final UserRankingData? user;
  const _RankRow({required this.rank, required this.user});
}
