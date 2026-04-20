import 'package:flutter/services.dart';

/// 認証サービス（WearOS連携用）
class AuthService {
  static const _channel = MethodChannel('com.sabori.app/auth');

  /// CognitoユーザーIDをSharedPreferencesに保存（WearOS連携用）
  static Future<bool> saveCognitoUserId(String userId) async {
    try {
      final result = await _channel.invokeMethod<bool>('saveCognitoUserId', {
        'userId': userId,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to save Cognito User ID: $e');
      return false;
    }
  }

  /// 保存されたCognitoユーザーIDを取得
  static Future<String?> getCognitoUserId() async {
    try {
      final result = await _channel.invokeMethod<String>('getCognitoUserId');
      return result;
    } on PlatformException catch (e) {
      print('Failed to get Cognito User ID: $e');
      return null;
    }
  }
}