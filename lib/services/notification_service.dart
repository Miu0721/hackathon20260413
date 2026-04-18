import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_constants.dart';

/// 通知サービス（ローカル通知のみ・Android専用）
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static final _random = Random();

  /// 初期化
  static Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        print('通知タップ: ${response.payload}');
      },
    );
  }

  /// 通知権限リクエスト
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  /// サイの警告通知
  static Future<void> showRhinoNotification({
    required RhinoMode mode,
    String? appName,
  }) async {
    final message = _getRandomMessage(mode);
    final title = appName != null ? '$appNameの使いすぎサイ！🦏' : 'SNS使いすぎサイ！🦏';

    const androidDetails = AndroidNotificationDetails(
      'rhino_alert',
      'サイの警告通知',
      channelDescription: 'SNS使用時間超過の警告通知',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    await _plugin.show(
      _random.nextInt(10000),
      title,
      message,
      const NotificationDetails(android: androidDetails),
    );
  }

  /// 日次レポート通知
  static Future<void> showDailyReportNotification({
    required Duration totalUsage,
    required int overLimitCount,
  }) async {
    final hours = totalUsage.inHours;
    final minutes = totalUsage.inMinutes % 60;

    const androidDetails = AndroidNotificationDetails(
      'daily_report',
      '日次レポート',
      channelDescription: '1日のSNS使用時間レポート',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    await _plugin.show(
      99999,
      '📊 今日のSNSレポートサイ！',
      '合計使用時間: ${hours}時間${minutes}分 / 制限超過: $overLimitCount回',
      const NotificationDetails(android: androidDetails),
    );
  }

  /// ランダムメッセージ取得
  static String _getRandomMessage(RhinoMode mode) {
    final List<String> messages;
    switch (mode) {
      case RhinoMode.strict:
        messages = strictMessages;
      case RhinoMode.gentle:
        messages = gentleMessages;
      case RhinoMode.funny:
        messages = funnyMessages;
    }
    return messages[_random.nextInt(messages.length)];
  }
}
