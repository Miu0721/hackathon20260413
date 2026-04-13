/// SNSアプリの使用時間データモデル
class AppUsageData {
  final String packageName;
  final String appName;
  final Duration usageTime;
  final DateTime date;

  const AppUsageData({
    required this.packageName,
    required this.appName,
    required this.usageTime,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'packageName': packageName,
        'appName': appName,
        'usageTimeMinutes': usageTime.inMinutes,
        'date': date.toIso8601String(),
      };

  factory AppUsageData.fromJson(Map<String, dynamic> json) => AppUsageData(
        packageName: json['packageName'] as String,
        appName: json['appName'] as String,
        usageTime: Duration(minutes: json['usageTimeMinutes'] as int),
        date: DateTime.parse(json['date'] as String),
      );
}

/// 日次レポートデータ
class DailyReport {
  final DateTime date;
  final List<AppUsageData> appUsages;
  final int overLimitCount;
  final Duration totalUsage;
  final Duration savedTime;

  const DailyReport({
    required this.date,
    required this.appUsages,
    required this.overLimitCount,
    required this.totalUsage,
    required this.savedTime,
  });
}

/// チャレンジデータ
class Challenge {
  final String id;
  final String title;
  final Duration targetTime;
  final DateTime date;
  final bool isAchieved;

  const Challenge({
    required this.id,
    required this.title,
    required this.targetTime,
    required this.date,
    required this.isAchieved,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetTimeMinutes': targetTime.inMinutes,
        'date': date.toIso8601String(),
        'isAchieved': isAchieved,
      };

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
        id: json['id'] as String,
        title: json['title'] as String,
        targetTime: Duration(minutes: json['targetTimeMinutes'] as int),
        date: DateTime.parse(json['date'] as String),
        isAchieved: json['isAchieved'] as bool,
      );
}
