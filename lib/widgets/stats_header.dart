import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_progress.dart';
import '../providers/progress_provider.dart';
import '../theme/app_theme.dart';

/// 顶部状态栏：Streak 🔥 / XP ⭐ / 红心 ❤️（点红心可补满，MVP 免费）。
class StatsHeader extends ConsumerWidget {
  const StatsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Stat(icon: '🐸', value: 'LinguaFrog', color: AppColors.greenDark),
          _Stat(
            icon: '🔥',
            value: '${progress.streak}',
            color: const Color(0xFFFF9600),
          ),
          _Stat(icon: '⭐', value: '${progress.xp}', color: AppColors.yellow),
          GestureDetector(
            onTap: () => _showHeartsDialog(context, ref, progress),
            child: _Stat(
              icon: '❤️',
              value: '${progress.hearts}',
              color: AppColors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _showHeartsDialog(
    BuildContext context,
    WidgetRef ref,
    UserProgress progress,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('❤️ 红心'),
        content: Text(
          progress.hearts >= UserProgress.maxHearts
              ? '红心已满，奶蛙元气满满！'
              : '当前 ${progress.hearts}/${UserProgress.maxHearts} 颗，'
                  '每 30 分钟自动恢复 1 颗。\nMVP 阶段可以免费补满。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('关闭'),
          ),
          if (progress.hearts < UserProgress.maxHearts)
            TextButton(
              onPressed: () {
                ref.read(progressProvider.notifier).refillHearts();
                Navigator.pop(dialogContext);
              },
              child: const Text('免费补满'),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.color});

  final String icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
