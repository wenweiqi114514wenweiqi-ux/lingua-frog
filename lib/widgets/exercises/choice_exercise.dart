import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/course.dart';
import '../../services/tts_service.dart';
import '../../theme/app_theme.dart';
import '../option_button.dart';

/// 选词翻译 + 听力选择共用组件。
/// [selected] 为当前选中下标（未选为 null），[checked] 表示已判分。
class ChoiceExercise extends ConsumerWidget {
  const ChoiceExercise({
    super.key,
    required this.exercise,
    required this.selected,
    required this.checked,
    required this.onSelect,
  });

  final Exercise exercise;
  final int? selected;
  final bool checked;
  final ValueChanged<int> onSelect;

  bool get _isListen => exercise.type == ExerciseType.listenChoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isListen ? '听一听，选出正确意思' : '选出正确翻译',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('🐸', style: TextStyle(fontSize: 52)),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.greyLight, width: 2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isListen ? '🔊 点喇叭听发音' : exercise.prompt,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 34,
                      color: AppColors.blue,
                      icon: const Icon(Icons.volume_up_rounded),
                      onPressed: () {
                        final text = exercise.audioText ?? exercise.prompt;
                        ref.read(ttsServiceProvider).speak(text);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        for (var i = 0; i < exercise.options.length; i++) ...[
          OptionButton(
            label: exercise.options[i],
            state: _stateFor(i),
            onTap: checked ? null : () => onSelect(i),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  OptionState _stateFor(int index) {
    if (!checked) {
      return index == selected ? OptionState.selected : OptionState.normal;
    }
    if (index == exercise.answer) return OptionState.correct;
    if (index == selected) return OptionState.wrong;
    return OptionState.disabled;
  }
}
