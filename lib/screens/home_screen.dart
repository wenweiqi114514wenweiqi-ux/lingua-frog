import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../providers/progress_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stats_header.dart';
import 'lesson_screen.dart';

/// 首页：蛇形关卡路径地图，一课一关，解锁前进。
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StatsHeader(),
            const Divider(height: 1, color: AppColors.greyLight),
            Expanded(
              child: courseAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('课程加载失败：$error'),
                  ),
                ),
                data: (course) {
                  final lessons = course.allLessons;
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 40),
                    children: [
                      for (final unit in course.units) ...[
                        _UnitBanner(unit: unit),
                        for (var i = 0; i < unit.lessons.length; i++)
                          _LessonNode(
                            lesson: unit.lessons[i],
                            indexInPath: lessons.indexOf(unit.lessons[i]),
                            completed: progress
                                .isLessonCompleted(unit.lessons[i].id),
                            unlocked: _isUnlocked(
                              lessons,
                              lessons.indexOf(unit.lessons[i]),
                              progress.completedLessonIds,
                            ),
                          ),
                      ],
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          '🐸 更多单元正在路上…',
                          style: TextStyle(color: AppColors.grey),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 第一关默认解锁；其余关卡需上一关完成（已完成的关卡永远可重玩）。
  bool _isUnlocked(
    List<Lesson> lessons,
    int index,
    Set<String> completedIds,
  ) {
    if (index <= 0) return true;
    if (completedIds.contains(lessons[index].id)) return true;
    return completedIds.contains(lessons[index - 1].id);
  }
}

class _UnitBanner extends StatelessWidget {
  const _UnitBanner({required this.unit});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: AppColors.greenDark, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unit.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (unit.description.isNotEmpty)
                  Text(
                    unit.description,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
              ],
            ),
          ),
          const Text('🐸', style: TextStyle(fontSize: 36)),
        ],
      ),
    );
  }
}

class _LessonNode extends ConsumerWidget {
  const _LessonNode({
    required this.lesson,
    required this.indexInPath,
    required this.completed,
    required this.unlocked,
  });

  final Lesson lesson;
  final int indexInPath;
  final bool completed;
  final bool unlocked;

  /// 蛇形路径横向偏移（周期 8 步，左右摆动）。
  static const _offsets = [0.0, 56.0, 88.0, 56.0, 0.0, -56.0, -88.0, -56.0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offset = _offsets[indexInPath % _offsets.length];
    final Color color;
    final Color shadow;
    final IconData icon;
    if (completed) {
      color = AppColors.yellow;
      shadow = const Color(0xFFE0A800);
      icon = Icons.check_rounded;
    } else if (unlocked) {
      color = AppColors.green;
      shadow = AppColors.greenDark;
      icon = Icons.star_rounded;
    } else {
      color = AppColors.greyLight;
      shadow = AppColors.grey;
      icon = Icons.lock_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Transform.translate(
        offset: Offset(offset, 0),
        child: Column(
          children: [
            GestureDetector(
              onTap: unlocked ? () => _startLesson(context, ref) : null,
              child: Container(
                width: 76,
                height: 70,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(38),
                  boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 6))],
                ),
                child: Icon(icon, color: Colors.white, size: 38),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              lesson.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: unlocked ? AppColors.ink : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startLesson(BuildContext context, WidgetRef ref) {
    final hearts = ref.read(progressProvider).hearts;
    if (hearts <= 0) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('❤️ 红心用完啦'),
          content: const Text('奶蛙需要休息一下。MVP 阶段可以免费补满再继续。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('先不学了'),
            ),
            TextButton(
              onPressed: () {
                ref.read(progressProvider.notifier).refillHearts();
                Navigator.pop(dialogContext);
                _pushLesson(context);
              },
              child: const Text('免费补满'),
            ),
          ],
        ),
      );
      return;
    }
    _pushLesson(context);
  }

  void _pushLesson(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(lesson: lesson),
      ),
    );
  }
}
