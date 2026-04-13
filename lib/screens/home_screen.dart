import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../models/app_usage.dart';
import '../providers/app_providers.dart';
import '../services/usage_stats_service.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _refreshTimer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsageData();
    // 30秒ごとに使用時間を更新
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadUsageData(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadUsageData() async {
    final usages = await UsageStatsService.getTodayUsage();
    if (!mounted) return;

    ref.read(usageDataProvider.notifier).updateUsage(usages);

    // 制限時間チェック
    final timeLimit = ref.read(timeLimitProvider);
    final totalMinutes =
        usages.fold<int>(0, (sum, u) => sum + u.usageTime.inMinutes);

    if (totalMinutes > timeLimit) {
      final mode = ref.read(rhinoModeProvider);
      final soundEnabled = ref.read(soundEnabledProvider);

      await NotificationService.showRhinoNotification(mode: mode);
      if (soundEnabled) {
        await SoundService.playRhinoSound();
      }
      ref.read(overLimitCountProvider.notifier).increment();
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final usageData = ref.watch(usageDataProvider);
    final timeLimit = ref.watch(timeLimitProvider);
    final totalUsage = ref.watch(totalUsageProvider);
    final overLimitCount = ref.watch(overLimitCountProvider);
    final totalMinutes = totalUsage.inMinutes;
    final isOverLimit = totalMinutes > timeLimit;

    return RefreshIndicator(
      onRefresh: _loadUsageData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // サイのキャラクター
            RhinoCharacter(
              isAngry: isOverLimit,
              message: isOverLimit
                  ? '使いすぎサイ！📱💢'
                  : totalMinutes > timeLimit * 0.7
                      ? 'そろそろ注意サイ…🦏'
                      : 'いい調子サイ！🦏✨',
            ),

            const SizedBox(height: 24),

            // 合計使用時間の円形インジケーター
            _buildTotalUsageCard(context, totalMinutes, timeLimit, isOverLimit),

            const SizedBox(height: 16),

            // 統計カード
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: '制限時間',
                      value: '$timeLimit分',
                      icon: Icons.timer,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      title: '超過回数',
                      value: '$overLimitCount回',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      title: '残り時間',
                      value: isOverLimit
                          ? '超過！'
                          : '${timeLimit - totalMinutes}分',
                      icon: Icons.hourglass_bottom,
                      color: isOverLimit ? Colors.red : Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // アプリ別使用時間
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'アプリ別使用時間',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              )
            else
              ...targetApps.map((app) {
                final usage = usageData.firstWhere(
                  (u) => u.packageName == app.packageName,
                  orElse: () => AppUsageData(
                    packageName: app.packageName,
                    appName: app.name,
                    usageTime: Duration.zero,
                    date: DateTime.now(),
                  ),
                );
                return UsageBar(
                  appName: app.name,
                  icon: app.icon,
                  color: app.color,
                  usageTime: usage.usageTime,
                  limitTime: Duration(minutes: timeLimit),
                );
              }),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalUsageCard(
    BuildContext context,
    int totalMinutes,
    int timeLimit,
    bool isOverLimit,
  ) {
    final ratio = timeLimit > 0
        ? (totalMinutes / timeLimit).clamp(0.0, 1.0)
        : 0.0;
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              '📱 今日の合計使用時間',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation(
                      isOverLimit ? Colors.red : primaryColor,
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hours > 0 ? '${hours}h ${mins}m' : '${mins}m',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isOverLimit ? Colors.red : null,
                              ),
                        ),
                        Text(
                          '/ $timeLimit分',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
