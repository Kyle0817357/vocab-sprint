import 'package:material_ui/material_ui.dart';

/// Original Vocab Sprint visual tokens. Light classroom theme, not a clone of
/// any commercial tutoring product.
class AppColors {
  static const ink = Color(0xFF173028);
  static const teal = Color(0xFF0F6E56);
  static const tealDeep = Color(0xFF0A4F3E);
  static const tealSoft = Color(0xFFD8F0E7);
  static const cream = Color(0xFFF4F7F5);
  static const card = Color(0xFFFFFFFF);
  static const amber = Color(0xFFC98412);
  static const amberSoft = Color(0xFFFFF3D8);
  static const coral = Color(0xFFC4513A);
  static const coralSoft = Color(0xFFF8E4DF);
  static const slate = Color(0xFF5C6B66);
  static const line = Color(0xFFD5E0DA);
  static const learned = Color(0xFF1F7A8C);
  static const learnedSoft = Color(0xFFD7EEF2);
}

class AppBreakpoints {
  static const double rail = 900;

  static bool useRail(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= rail;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;
}

class AppTheme {
  static const fontFamily = 'NotoSansSC';
  static const fontFamilyFallback = ['Noto Sans', 'DejaVu Sans', 'Roboto'];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: Brightness.light,
      primary: AppColors.teal,
      onPrimary: Colors.white,
      secondary: AppColors.amber,
      surface: AppColors.card,
      onSurface: AppColors.ink,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      scaffoldBackgroundColor: AppColors.cream,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: AppColors.line),
        backgroundColor: AppColors.card,
        selectedColor: AppColors.tealSoft,
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.tealSoft,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.tealDeep : AppColors.slate,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.tealSoft,
        selectedIconTheme: IconThemeData(color: AppColors.tealDeep),
        unselectedIconTheme: IconThemeData(color: AppColors.slate),
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: AppColors.tealDeep,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: AppColors.slate,
        ),
      ),
      dividerColor: AppColors.line,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

String formatStudyDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) {
    return '$hours小时$minutes分';
  }
  if (duration.inMinutes > 0) {
    final seconds = duration.inSeconds.remainder(60);
    if (seconds == 0) {
      return '${duration.inMinutes}分';
    }
    return '${duration.inMinutes}分$seconds秒';
  }
  return '${duration.inSeconds}秒';
}
