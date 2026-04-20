import 'package:flutter/material.dart';

/// テスト時は true にすると制限時間スライダーが 1〜45分（1分刻み）になります
/// 本番リリース前に false に戻してください
const bool kTestMode = false;

/// テストモード用スライダー設定
const double kTimeLimitMin = kTestMode ? 1.0 : 10.0;
const double kTimeLimitMax = kTestMode ? 45.0 : 180.0;
const int kTimeLimitDivisions = kTestMode ? 44 : 17; // 1〜45を1刻み=44 / 10〜180を10刻み=17
const String kTimeLimitMinLabel = kTestMode ? '1分' : '10分';
const String kTimeLimitMaxLabel = kTestMode ? '45分' : '180分';

/// 監視対象SNSアプリ
class SnsApp {
  final String name;
  final String packageName;
  final IconData icon;
  final Color color;

  const SnsApp({
    required this.name,
    required this.packageName,
    required this.icon,
    required this.color,
  });
}

final List<SnsApp> targetApps = [
  const SnsApp(
    name: 'Instagram',
    packageName: 'com.instagram.android',
    icon: Icons.camera_alt,
    color: Color(0xFFE1306C),
  ),
  const SnsApp(
    name: 'X (Twitter)',
    packageName: 'com.twitter.android',
    icon: Icons.tag,
    color: Color(0xFF1DA1F2),
  ),
  const SnsApp(
    name: 'TikTok',
    packageName: 'com.zhiliaoapp.musically',
    icon: Icons.music_note,
    color: Color(0xFF010101),
  ),
];

/// サイの通知モード
enum RhinoMode {
  normal, // 通常モード
  urusai, // うるサイモード
}

extension RhinoModeExtension on RhinoMode {
  String get label {
    switch (this) {
      case RhinoMode.normal:
        return '通常モード 🦏';
      case RhinoMode.urusai:
        return 'うるサイモード 🦏💢';
    }
  }

  String get description {
    switch (this) {
      case RhinoMode.normal:
        return '制限超過時に通知、再通知間隔で段階的に強化';
      case RhinoMode.urusai:
        return '制限超過から約1秒ごとに連続通知！';
    }
  }
}

/// 通常モード：初回通知（やさしめ）
const normalFirstMessages = [
  '制限時間になりました。SNSをやめてくだサイ！🦏',
  '制限時間を超えました。そろそろ休憩しなサイ🦏',
  '時間です！SNSから離れてくだサイ🦏',
];

/// 通常モード：再通知（少し強め）
const normalRepeatMessages = [
  '同じことを言わせないでね？今すぐやめなサイ！🦏💢',
  'まだ見てるの？そろそろ終わりにしなサイ！🦏',
  '時間オーバーです。今すぐやめるべきです！🦏💢',
  'いい加減にするサイ！スマホを置きなサイ！🦏',
  'まだSNS見てるサイか？やめなサイ！🦏💢',
  '何度も言わせないでほしいサイ！やめなサイ！🦏',
];

/// うるサイモード：連続通知メッセージ
const urusaiMessages = [
  'やめなサイ！やめなサイ！やめなサイ！🦏💢💢💢',
  'まだ見てる！？今すぐやめなサイ！！🦏💢',
  'ストップ！！SNSやめなサイ！！！🦏🚨',
  '警告！警告！時間オーバー！！🚨🦏',
  'やめろサイ！！やめろサイ！！🦏💢💢',
  'うるサイ！うるサイ！やめるまで止まらないサイ！🦏',
  'サイはマジで怒ってるサイ！！！🦏💢💢💢',
  '今すぐ閉じるサイ！！聞こえてるサイ！？🦏',
];

/// デフォルト制限時間（分）
const int defaultTimeLimitMinutes = 180;

/// デフォルト通知間隔（分）
const int defaultNotificationIntervalMinutes = 5;

/// アプリテーマカラー - Stripe風デザイン
const Color primaryColor = Color(0xFF533AFD); // Stripe Purple
const Color accentColor = Color(0xFF533AFD); // Stripe Purple (CTA)
const Color secondaryColor = Color(0xFF4434D4); // Purple Hover
const Color questColor = Color(0xFFEA2261); // Ruby (decorative accent)
const Color expBarColor = Color(0xFF15BE53); // Success Green
const Color darkBg = Color(0xFF0D253D); // Dark Navy
const Color darkCard = Color(0xFF1C1E54); // Brand Dark
const Color lightBg = Color(0xFFFFFFFF); // Pure White
const Color woodBrown = Color(0xFF273951); // Label color
const Color stoneGray = Color(0xFF64748D); // Body text (slate)
const Color magicBlue = Color(0xFF2874AD); // Info blue
const Color rarityGold = Color(0xFFF96BEE); // Magenta accent
