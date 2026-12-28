import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 答题后底部反馈条：答对绿色庆祝，答错红色讲解。
class FeedbackBar extends StatelessWidget {
  const FeedbackBar({
    super.key,
    required this.correct,
    required this.explanation,
    required this.onContinue,
    this.continueLabel = '继续',
  });

  final bool correct;
  final String explanation;
  final VoidCallback onContinue;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    final bg = correct ? AppColors.greenLight : AppColors.redLight;
    final fg = correct ? AppColors.greenDark : const Color(0xFFEA2B2B);
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(correct ? '🎉' : '🐸', style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Text(
                correct ? '答对啦！' : '差一点点',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
            ],
          ),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              explanation,
              style: TextStyle(fontSize: 15, color: fg, height: 1.4),
            ),
          ],
          const SizedBox(height: 16),
          ChunkyButton(
            label: continueLabel,
            onPressed: onContinue,
            color: correct ? AppColors.green : AppColors.red,
            shadowColor: correct ? AppColors.greenDark : const Color(0xFFD33131),
          ),
        ],
      ),
    );
  }
}
