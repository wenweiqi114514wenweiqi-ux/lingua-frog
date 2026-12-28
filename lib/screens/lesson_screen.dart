import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../providers/progress_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/exercises/choice_exercise.dart';
import '../widgets/exercises/match_pairs_exercise.dart';
import '../widgets/feedback_bar.dart';

/// 答题页：进度条 + 红心，逐题作答，即时反馈，通关结算 XP/Streak。
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  static const int _xpPerExercise = 10;

  int _index = 0;
  int? _selected;
  bool _checked = false;
  bool _lastCorrect = false;
  int _correctCount = 0;
  int _xpEarned = 0;
  bool _finished = false;
  bool _failed = false;
  bool _matchDone = false;
  int _matchWrongCount = 0;

  Exercise get _exercise => widget.lesson.exercises[_index];
  int get _total => widget.lesson.exercises.length;
  bool get _isMatch => _exercise.type == ExerciseType.matchPairs;

  void _check() {
    if (_isMatch) {
      // 配对题在全部配对完成时才允许检查。
      if (!_matchDone) return;
      setState(() {
        _checked = true;
        _lastCorrect = _matchWrongCount == 0;
        _correctCount += 1;
        _xpEarned += _matchWrongCount == 0 ? _xpPerExercise : 5;
      });
      return;
    }
    if (_selected == null) return;
    final correct = _selected == _exercise.answer;
    if (!correct) {
      ref.read(progressProvider.notifier).loseHeart();
    }
    setState(() {
      _checked = true;
      _lastCorrect = correct;
      if (correct) {
        _correctCount += 1;
        _xpEarned += _xpPerExercise;
      }
    });
  }

  void _continue() {
    final hearts = ref.read(progressProvider).hearts;
    if (!_lastCorrect && hearts <= 0) {
      setState(() => _failed = true);
      return;
    }
    if (_index + 1 >= _total) {
      ref
          .read(progressProvider.notifier)
          .completeLesson(widget.lesson.id, _xpEarned);
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index += 1;
      _selected = null;
      _checked = false;
      _matchDone = false;
      _matchWrongCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResult(context);
    if (_failed) return _buildFailed(context);

    final hearts = ref.watch(progressProvider).hearts;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 20, 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.grey, size: 30),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _index / _total,
                        minHeight: 16,
                        backgroundColor: AppColors.greyLight,
                        valueColor:
                            const AlwaysStoppedAnimation(AppColors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text('❤️', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 4),
                  Text(
                    '$hearts',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.red,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: _isMatch
                    ? MatchPairsExercise(
                        key: ValueKey('match-$_index'),
                        exercise: _exercise,
                        onComplete: (wrongCount) {
                          setState(() {
                            _matchDone = true;
                            _matchWrongCount = wrongCount;
                          });
                        },
                      )
                    : ChoiceExercise(
                        exercise: _exercise,
                        selected: _selected,
                        checked: _checked,
                        onSelect: (i) => setState(() => _selected = i),
                      ),
              ),
            ),
            if (_checked)
              FeedbackBar(
                correct: _lastCorrect,
                explanation: _exercise.explanation,
                onContinue: _continue,
                continueLabel: _index + 1 >= _total ? '完成' : '继续',
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: ChunkyButton(
                  label: '检查',
                  onPressed: (_isMatch ? _matchDone : _selected != null)
                      ? _check
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final accuracy =
        _total == 0 ? 100 : (_correctCount * 100 / _total).round();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const Text('🐸', style: TextStyle(fontSize: 110)),
              const SizedBox(height: 12),
              const Text(
                '关卡完成！',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.greenDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '奶蛙说：${widget.lesson.title} 拿下啦 🎉',
                style: const TextStyle(fontSize: 16, color: AppColors.grey),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  _ResultCard(
                    label: '获得 XP',
                    value: '+$_xpEarned ⭐',
                    color: AppColors.yellow,
                  ),
                  const SizedBox(width: 14),
                  _ResultCard(
                    label: '正确率',
                    value: '$accuracy%',
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 14),
                  _ResultCard(
                    label: '连续打卡',
                    value: '${progress.streak} 天 🔥',
                    color: const Color(0xFFFF9600),
                  ),
                ],
              ),
              const Spacer(),
              ChunkyButton(
                label: '回到地图',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFailed(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const Text('🐸💔', style: TextStyle(fontSize: 90)),
              const SizedBox(height: 16),
              const Text(
                '红心用完啦',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '休息一下，或者补满红心再战。\nMVP 阶段补心免费。',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.grey),
              ),
              const Spacer(),
              ChunkyButton(
                label: '免费补满，重新开始',
                onPressed: () {
                  ref.read(progressProvider.notifier).refillHearts();
                  setState(() {
                    _index = 0;
                    _selected = null;
                    _checked = false;
                    _correctCount = 0;
                    _xpEarned = 0;
                    _failed = false;
                    _matchDone = false;
                    _matchWrongCount = 0;
                  });
                },
              ),
              const SizedBox(height: 14),
              ChunkyButton(
                label: '回到地图',
                color: Colors.white,
                shadowColor: AppColors.greyLight,
                textColor: AppColors.blue,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
