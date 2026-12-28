import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum OptionState { normal, selected, correct, wrong, disabled }

/// 选择题选项按钮：圆润描边，选中变蓝，判分后变绿/红。
class OptionButton extends StatelessWidget {
  const OptionButton({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    late final Color border;
    late final Color background;
    late final Color text;
    switch (state) {
      case OptionState.selected:
        border = AppColors.blue;
        background = const Color(0xFFDDF4FF);
        text = const Color(0xFF1899D6);
      case OptionState.correct:
        border = AppColors.green;
        background = AppColors.greenLight;
        text = AppColors.greenDark;
      case OptionState.wrong:
        border = AppColors.red;
        background = AppColors.redLight;
        text = const Color(0xFFEA2B2B);
      case OptionState.disabled:
        border = AppColors.greyLight;
        background = Colors.white;
        text = AppColors.grey;
      case OptionState.normal:
        border = AppColors.greyLight;
        background = Colors.white;
        text = AppColors.ink;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(color: border, offset: const Offset(0, 3)),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: text,
          ),
        ),
      ),
    );
  }
}
