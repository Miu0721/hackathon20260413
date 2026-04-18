import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:web/web.dart' as web;
import '../constants/app_constants.dart';

/// 通知サービス（サイの性格モード対応 + FCM）
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final _random = Random();

  /// 初期化
  static Future<void> initialize() async {
    // ローカル通知の初期設定
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        print('ローカル通知タップ: ${response.payload}');
        _handleNotificationTap(response.payload);
      },
    );
  }

  /// 通知権限リクエスト（FCM + ローカル通知）
  static Future<bool> requestPermission() async {
    // FCM権限リクエスト
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    final granted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;

    if (granted) {
      print('通知が許可されました');
    } else {
      print('通知が拒否されました');
    }

    // Android ローカル通知権限
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
    }

    return granted;
  }

  /// FCMトークンを取得してサーバーに送信
  static Future<String?> registerToken() async {
    // 現在のトークンを取得
    final token = await _messaging.getToken();
    if (token != null) {
      print('FCM トークン: $token');
      await _sendTokenToServer(token);
    }

    // トークンが更新されたときのリスナー
    _messaging.onTokenRefresh.listen((newToken) {
      print('トークン更新: $newToken');
      _sendTokenToServer(newToken);
    });

    return token;
  }

  /// サーバーにトークンを送信
  static Future<void> _sendTokenToServer(String token) async {
    // TODO: 実際のサーバーエンドポイントに送信
    // final uri = Uri.parse('https://api.example.com/device-tokens');
    // final response = await http.post(
    //   uri,
    //   headers: {'Content-Type': 'application/json'},
    //   body: jsonEncode({
    //     'user_id': currentUserId,
    //     'token': token,
    //     'platform': Platform.isAndroid ? 'android' : 'ios',
    //   }),
    // );
    print('トークンをサーバーに送信（未実装）: $token');
  }

  /// FCM通知リスナーを設定
  static Future<void> setupFCMListeners() async {
    // 1. フォアグラウンド受信
    FirebaseMessaging.onMessage.listen((message) {
      print('フォアグラウンドで受信: ${message.notification?.title}');
      _showLocalNotificationFromRemote(message);
    });

    // 2. バックグラウンド → タップで復帰
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('通知タップで復帰: ${message.data}');
      _handleRemoteNotificationTap(message);
    });

    // 3. 終了状態 → タップで起動
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleRemoteNotificationTap(initialMessage);
    }
  }

  /// フォアグラウンドでFCM通知をローカル通知として表示
  static void _showLocalNotificationFromRemote(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final title = notification.title ?? 'お知らせ';
    final body = notification.body ?? '';

    if (kIsWeb) {
      // Web: ブラウザのNotification APIを使用
      _showWebNotification(title, body);
    } else {
      // Android/iOS: flutter_local_notificationsを使用
      const androidDetails = AndroidNotificationDetails(
        'fcm_channel',
        'プッシュ通知',
        channelDescription: 'サーバーからのプッシュ通知',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      _plugin.show(
        notification.hashCode,
        title,
        body,
        details,
        payload: jsonEncode(message.data),
      );
    }
  }

  /// Web用の通知表示
  static void _showWebNotification(String title, String body) {
    try {
      final notification = web.Notification(
        title,
        web.NotificationOptions(body: body, icon: 'icons/Icon-192.png'),
      );
      // 通知を表示（自動的に表示される）
      print('Web通知を表示: $title');
    } catch (e) {
      print('Web通知エラー: $e');
    }
  }

  /// FCM通知タップ時の処理
  static void _handleRemoteNotificationTap(RemoteMessage message) {
    final type = message.data['type'];
    print('通知タイプ: $type');
    // TODO: 画面遷移などの処理
  }

  /// ローカル通知タップ時の処理
  static void _handleNotificationTap(String? payload) {
    if (payload == null) return;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      print('通知データ: $data');
      // TODO: 画面遷移などの処理
    } catch (e) {
      print('ペイロード解析エラー: $e');
    }
  }

  /// サイの性格モードに応じた通知を送信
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
      styleInformation: BigTextStyleInformation(''),
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      _random.nextInt(10000),
      title,
      message,
      details,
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

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      99999,
      '📊 今日のSNSレポートサイ！',
      '合計使用時間: ${hours}時間${minutes}分 / 制限超過: $overLimitCount回',
      details,
    );
  }

  /// モードに応じたランダムメッセージ取得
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
