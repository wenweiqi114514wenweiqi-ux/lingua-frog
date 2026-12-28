import 'package:flutter/material.dart';

/// 多邻国式圆润绿色系，但不使用任何猫头鹰元素；
/// 吉祥物是戴红围巾的奶蛙 🐸（红围巾色用作点缀色）。
class AppColors {
  static const green = Color(0xFF58CC02);
  static const greenDark = Color(0xFF46A302);
  static const greenLight = Color(0xFFD7FFB8);
  static const red = Color(0xFFFF4B4B);
  static const redLight = Color(0xFFFFDFE0);
  static const scarfRed = Color(0xFFE63946);
  static const blue = Color(0xFF1CB0F6);
  static const yellow = Color(0xFFFFC800);
  static const ink = Color(0xFF3C3C3C);
  static const grey = Color(0xFFAFAFAF);
  static const greyLight = Color(0xFFE5E5E5);
  static const background = Color(0xFFFFFFFF);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    error: AppColors.red,
    surface: AppColors.background,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamilyFallback: const ['Noto Sans CJK SC', 'PingFang SC'],
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: true,
    ),
  );
}

/// 圆润大按钮（带底部「厚度」阴影的多邻国式按钮）。
class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.green,
    this.shadowColor = AppColors.greenDark,
    this.textColor = Colors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? color : AppColors.greyLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: enabled ? shadowColor : AppColors.grey,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: enabled ? textColor : AppColors.grey,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
