import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_service.dart';
import '../providers/app_providers.dart';

/// ランキングデータの自動同期サービス
class RankingSyncService {
  static Timer? _syncTimer;

  /// 定期同期を開始（10分ごと）
  static void startPeriodicSync(WidgetRef ref) {
    _syncTimer?.cancel();

    _syncTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      syncUserData(ref);
    });

    // 初回同期
    syncUserData(ref);
  }

  /// 定期同期を停止
  static void stopPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  /// ユーザーデータを同期
  static Future<bool> syncUserData(WidgetRef ref) async {
    try {
      final userId = FirebaseService.currentUserId;
      print('[RankingSync] Current user ID: $userId');

      if (userId == null) {
        print('[RankingSync] ERROR: No user ID found');
        return false;
      }

      // 表示名を取得（設定されていない場合はユーザーIDから生成）
      var displayName = ref.read(displayNameProvider);
      if (displayName == 'あなた' || displayName.isEmpty) {
        // ユーザーIDの最後の6文字を使用してユニークな名前を生成
        final suffix = userId.length > 6 ? userId.substring(userId.length - 6) : userId;
        displayName = 'ユーザー_$suffix';
      }

      final streakDays = ref.read(challengeProvider.notifier).streakDays;

      // 週の使用時間を計算
      final usages = ref.read(usageDataProvider);
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));

      int weeklyMinutes = 0;
      for (final usage in usages) {
        if (usage.date.isAfter(weekAgo) && usage.date.isBefore(now)) {
          weeklyMinutes += usage.usageTime.inMinutes;
        }
      }

      // 効率スコアを計算
      final timeLimit = ref.read(timeLimitProvider);
      final targetWeeklyMinutes = timeLimit * 7;
      double efficiencyScore = 0.0;

      if (weeklyMinutes == 0) {
        efficiencyScore = 100.0;
      } else if (weeklyMinutes <= targetWeeklyMinutes) {
        efficiencyScore = 100.0 - (weeklyMinutes / targetWeeklyMinutes * 20);
      } else {
        final over = weeklyMinutes - targetWeeklyMinutes;
        efficiencyScore = 80.0 - (over / targetWeeklyMinutes * 80);
        if (efficiencyScore < 0) efficiencyScore = 0;
      }

      // ストリークボーナス
      efficiencyScore += (streakDays * 0.5).clamp(0, 20);
      if (efficiencyScore > 100) efficiencyScore = 100;

      print('[RankingSync] Syncing data - Name: $displayName, Score: $efficiencyScore, Minutes: $weeklyMinutes, Streak: $streakDays');

      // Firestoreに送信
      final success = await FirebaseService.updateUserRanking(
        userId: userId,
        displayName: displayName.isEmpty ? 'ユーザー' : displayName,
        weeklyTotalMinutes: weeklyMinutes,
        streakDays: streakDays,
        efficiencyScore: efficiencyScore,
      );

      print('[RankingSync] Update result: $success');

      if (success) {
        // ランキングを再取得
        await ref.read(rankingDataProvider.notifier).fetch();
        print('[RankingSync] Ranking data refreshed');
      }

      return success;
    } catch (e) {
      print('[RankingSync] ERROR: $e');
      return false;
    }
  }

  /// 手動同期
  static Future<bool> manualSync(WidgetRef ref) async {
    return await syncUserData(ref);
  }
}