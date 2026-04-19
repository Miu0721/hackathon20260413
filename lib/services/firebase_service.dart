import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_usage.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get currentUserId => _auth.currentUser?.uid;

  /// 匿名ログイン
  static Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      print('Firebase anonymous sign-in error: $e');
      return null;
    }
  }

  /// 現在のユーザーを取得
  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// ユーザーデータをFirestoreに保存/更新（ランキング + WearOS用リアルタイムデータ）
  static Future<bool> updateUserRanking({
    required String userId,
    required String displayName,
    required int weeklyTotalMinutes,
    required int streakDays,
    required double efficiencyScore,
    int? todayTotalMinutes,
    int? timeLimitMinutes,
  }) async {
    try {
      final data = {
        'displayName': displayName,
        'weeklyTotalMinutes': weeklyTotalMinutes,
        'streakDays': streakDays,
        'efficiencyScore': efficiencyScore,
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      // WearOS用のリアルタイムデータも追加
      if (todayTotalMinutes != null && timeLimitMinutes != null) {
        data['todayTotalMinutes'] = todayTotalMinutes;
        data['timeLimitMinutes'] = timeLimitMinutes;
        data['usageRate'] = (todayTotalMinutes / timeLimitMinutes * 100).clamp(0.0, 100.0);
      }

      await _firestore.collection('users').doc(userId).set(data, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Failed to update user ranking: $e');
      return false;
    }
  }

  /// ランキングデータを取得（スコア順）
  static Future<List<UserRankingData>> getRankingsByScore({int limit = 100}) async {
    try {
      print('[Firebase] Fetching rankings by score...');
      final snapshot = await _firestore
          .collection('users')
          .orderBy('efficiencyScore', descending: true)
          .limit(limit)
          .get();

      print('[Firebase] Found ${snapshot.docs.length} users');

      final rankings = snapshot.docs.map((doc) {
        final data = doc.data();
        print('[Firebase] User: ${doc.id}, Name: ${data['displayName']}, Score: ${data['efficiencyScore']}');
        return UserRankingData(
          userId: doc.id,
          displayName: data['displayName'] as String? ?? 'Unknown',
          weeklyTotalMinutes: data['weeklyTotalMinutes'] as int? ?? 0,
          streakDays: data['streakDays'] as int? ?? 0,
          efficiencyScore: (data['efficiencyScore'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();

      return rankings;
    } catch (e) {
      print('[Firebase] Failed to get rankings by score: $e');
      return [];
    }
  }

  /// ランキングデータを取得（使用時間順）
  static Future<List<UserRankingData>> getRankingsByUsageTime({int limit = 100}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('weeklyTotalMinutes', descending: false)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserRankingData(
          userId: doc.id,
          displayName: data['displayName'] as String? ?? 'Unknown',
          weeklyTotalMinutes: data['weeklyTotalMinutes'] as int? ?? 0,
          streakDays: data['streakDays'] as int? ?? 0,
          efficiencyScore: (data['efficiencyScore'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
    } catch (e) {
      print('Failed to get rankings by usage time: $e');
      return [];
    }
  }

  /// ランキングデータを取得（連続達成日数順）
  static Future<List<UserRankingData>> getRankingsByStreak({int limit = 100}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('streakDays', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserRankingData(
          userId: doc.id,
          displayName: data['displayName'] as String? ?? 'Unknown',
          weeklyTotalMinutes: data['weeklyTotalMinutes'] as int? ?? 0,
          streakDays: data['streakDays'] as int? ?? 0,
          efficiencyScore: (data['efficiencyScore'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
    } catch (e) {
      print('Failed to get rankings by streak: $e');
      return [];
    }
  }

  /// 自分のランキング順位を取得
  static Future<int?> getMyRank(String userId, String sortBy) async {
    try {
      String orderField;
      bool descending;

      switch (sortBy) {
        case 'weeklyTotalMinutes':
          orderField = 'weeklyTotalMinutes';
          descending = false;
          break;
        case 'streakDays':
          orderField = 'streakDays';
          descending = true;
          break;
        default:
          orderField = 'efficiencyScore';
          descending = true;
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return null;

      final userData = userDoc.data()!;
      final userValue = userData[orderField];

      Query query = _firestore.collection('users');

      if (descending) {
        query = query.where(orderField, isGreaterThan: userValue);
      } else {
        query = query.where(orderField, isLessThan: userValue);
      }

      final snapshot = await query.get();
      return snapshot.size + 1;
    } catch (e) {
      print('Failed to get user rank: $e');
      return null;
    }
  }

  /// 使用時間データを保存（オプション）
  static Future<bool> saveUsageData({
    required String userId,
    required List<AppUsageData> usages,
  }) async {
    try {
      final batch = _firestore.batch();
      final userUsageRef = _firestore.collection('users').doc(userId).collection('usage');

      for (final usage in usages) {
        final docRef = userUsageRef.doc();
        batch.set(docRef, {
          ...usage.toJson(),
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      return true;
    } catch (e) {
      print('Failed to save usage data: $e');
      return false;
    }
  }

  /// チャレンジデータを保存（オプション）
  static Future<bool> saveChallenge({
    required String userId,
    required Challenge challenge,
  }) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('challenges')
          .doc(challenge.id)
          .set({
        ...challenge.toJson(),
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Failed to save challenge: $e');
      return false;
    }
  }
}