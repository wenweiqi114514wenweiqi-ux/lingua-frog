import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/course.dart';
import '../../services/tts_service.dart';
import '../../theme/app_theme.dart';

/// 配对题：左列外语、右列中文（打乱），点选一对，配对成功变绿锁定。
/// 全部配对完成时回调 [onComplete]，参数为配错次数。
class MatchPairsExercise extends ConsumerStatefulWidget {
  const MatchPairsExercise({
    super.key,
    required this.exercise,
    required this.onComplete,
  });

  final Exercise exercise;
  final ValueChanged<int> onComplete;

  @override
  ConsumerState<MatchPairsExercise> createState() =>
      _MatchPairsExerciseState();
}

class _MatchPairsExerciseState extends ConsumerState<MatchPairsExercise> {
  late final List<int> _rightOrder;
  int? _selectedLeft;
  int? _selectedRight;
  final Set<int> _matched = {};
  int _wrongCount = 0;
  bool _flashWrong = false;

  @override
  void initState() {
    super.initState();
    _rightOrder = List.generate(widget.exercise.pairs.length, (i) => i)
      ..shuffle();
    // 避免右列顺序与左列完全一致（看起来像没打乱）。
    if (_rightOrder.length > 1 &&
        List.generate(_rightOrder.length, (i) => i)
            .every((i) => _rightOrder[i] == i)) {
      final first = _rightOrder.removeAt(0);
      _rightOrder.add(first);
    }
  }

  void _tapLeft(int index) {
    if (_matched.contains(index)) return;
    ref.read(ttsServiceProvider).speak(widget.exercise.pairs[index][0]);
    setState(() => _selectedLeft = index);
    _tryMatch(right: _selectedRight);
  }

  void _tapRight(int pairIndex) {
    if (_matched.contains(pairIndex)) return;
    setState(() => _selectedRight = pairIndex);
    _tryMatch(right: pairIndex);
  }

  void _tryMatch({required int? right}) {
    final left = _selectedLeft;
    if (left == null || right == null) return;
    if (left == right) {
      setState(() {
        _matched.add(left);
        _selectedLeft = null;
        _selectedRight = null;
      });
      if (_matched.length == widget.exercise.pairs.length) {
        widget.onComplete(_wrongCount);
      }
    } else {
      setState(() {
        _wrongCount += 1;
        _flashWrong = true;
      });
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        setState(() {
          _flashWrong = false;
          _selectedLeft = null;
          _selectedRight = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairs = widget.exercise.pairs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '把对应的词配对',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '🐸 点左边的词还能听发音哦',
          style: TextStyle(fontSize: 15, color: AppColors.grey),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < pairs.length; i++) ...[
                    _PairTile(
                      label: pairs[i][0],
                      matched: _matched.contains(i),
                      selected: _selectedLeft == i,
                      wrong: _flashWrong && _selectedLeft == i,
                      onTap: () => _tapLeft(i),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  for (final pairIndex in _rightOrder) ...[
                    _PairTile(
                      label: pairs[pairIndex][1],
                      matched: _matched.contains(pairIndex),
                      selected: _selectedRight == pairIndex,
                      wrong: _flashWrong && _selectedRight == pairIndex,
                      onTap: () => _tapRight(pairIndex),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({
    required this.label,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final bool matched;
  final bool selected;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color border;
    final Color background;
    final Color text;
    if (matched) {
      border = AppColors.green;
      background = AppColors.greenLight;
      text = AppColors.greenDark;
    } else if (wrong) {
      border = AppColors.red;
      background = AppColors.redLight;
      text = const Color(0xFFEA2B2B);
    } else if (selected) {
      border = AppColors.blue;
      background = const Color(0xFFDDF4FF);
      text = const Color(0xFF1899D6);
    } else {
      border = AppColors.greyLight;
      background = Colors.white;
      text = AppColors.ink;
    }
    return GestureDetector(
      onTap: matched ? null : onTap,
      child: Opacity(
        opacity: matched ? 0.55 : 1,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
      ),
    );
  }
}
