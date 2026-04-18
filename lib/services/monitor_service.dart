import 'package:flutter/services.dart';

/// バックグラウンド監視サービス（Android専用）
class MonitorService {
  static const _channel = MethodChannel('com.sabori.app/monitor');

  /// 監視を開始
  static Future<bool> startMonitoring({
    required int timeLimitMinutes,
    required String mode, // "normal" or "urusai"
    int notificationIntervalMinutes = 5,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('startMonitoring', {
        'timeLimit': timeLimitMinutes,
        'mode': mode,
        'notifInterval': notificationIntervalMinutes,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print('監視開始エラー: $e');
      return false;
    }
  }

  /// 監視を停止
  static Future<bool> stopMonitoring() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopMonitoring');
      return result ?? false;
    } on PlatformException catch (e) {
      print('監視停止エラー: $e');
      return false;
    }
  }

  /// 監視中かどうか
  static Future<bool> isMonitoring() async {
    try {
      final result = await _channel.invokeMethod<bool>('isMonitoring');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// テスト通知を即座に発火（制限時間に関係なく動作確認用）
  static Future<bool> testNotify() async {
    try {
      final result = await _channel.invokeMethod<bool>('testNotify');
      return result ?? false;
    } on PlatformException catch (e) {
      print('テスト通知エラー: $e');
      return false;
    }
  }
}
