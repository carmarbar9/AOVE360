import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF847450);
  static const Color softGrey = Color(0xFFD9D9D9);
  static const Color lightGrey = Color(0xFFD7D7D7);
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1C1C1C);
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);
  static const Color transparent = Color(0x00000000);
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 30;
  static const double xxl = 45;
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.modalBorderColor,
    required this.priceTagStartColor,
    required this.priceTagEndColor,
    required this.priceTagBorderColor,
    required this.priceTagTextColor,
    required this.priceTagCurrencyColor,
    required this.successColor,
  });

  final Color modalBorderColor;
  final Color priceTagStartColor;
  final Color priceTagEndColor;
  final Color priceTagBorderColor;
  final Color priceTagTextColor;
  final Color priceTagCurrencyColor;
  final Color successColor;

  @override
  AppThemeColors copyWith({
    Color? modalBorderColor,
    Color? priceTagStartColor,
    Color? priceTagEndColor,
    Color? priceTagBorderColor,
    Color? priceTagTextColor,
    Color? priceTagCurrencyColor,
    Color? successColor,
  }) {
    return AppThemeColors(
      modalBorderColor: modalBorderColor ?? this.modalBorderColor,
      priceTagStartColor: priceTagStartColor ?? this.priceTagStartColor,
      priceTagEndColor: priceTagEndColor ?? this.priceTagEndColor,
      priceTagBorderColor: priceTagBorderColor ?? this.priceTagBorderColor,
      priceTagTextColor: priceTagTextColor ?? this.priceTagTextColor,
      priceTagCurrencyColor:
          priceTagCurrencyColor ?? this.priceTagCurrencyColor,
      successColor: successColor ?? this.successColor,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;

    return AppThemeColors(
      modalBorderColor:
          Color.lerp(modalBorderColor, other.modalBorderColor, t) ??
          modalBorderColor,
      priceTagStartColor:
          Color.lerp(priceTagStartColor, other.priceTagStartColor, t) ??
          priceTagStartColor,
      priceTagEndColor:
          Color.lerp(priceTagEndColor, other.priceTagEndColor, t) ??
          priceTagEndColor,
      priceTagBorderColor:
          Color.lerp(priceTagBorderColor, other.priceTagBorderColor, t) ??
          priceTagBorderColor,
      priceTagTextColor:
          Color.lerp(priceTagTextColor, other.priceTagTextColor, t) ??
          priceTagTextColor,
      priceTagCurrencyColor:
          Color.lerp(priceTagCurrencyColor, other.priceTagCurrencyColor, t) ??
          priceTagCurrencyColor,
      successColor:
          Color.lerp(successColor, other.successColor, t) ?? successColor,
    );
  }
}

extension AppThemeDataColors on ThemeData {
  Color get modalBorderColor {
    return extension<AppThemeColors>()?.modalBorderColor ??
        colorScheme.outlineVariant;
  }

  Color get priceTagStartColor {
    return extension<AppThemeColors>()?.priceTagStartColor ??
        colorScheme.primary;
  }

  Color get priceTagEndColor {
    return extension<AppThemeColors>()?.priceTagEndColor ?? colorScheme.primary;
  }

  Color get priceTagBorderColor {
    return extension<AppThemeColors>()?.priceTagBorderColor ??
        colorScheme.primary;
  }

  Color get priceTagTextColor {
    return extension<AppThemeColors>()?.priceTagTextColor ??
        colorScheme.onPrimary;
  }

  Color get priceTagCurrencyColor {
    return extension<AppThemeColors>()?.priceTagCurrencyColor ??
        colorScheme.onPrimary;
  }

  Color get successColor {
    return extension<AppThemeColors>()?.successColor ?? AppColors.success;
  }
}

class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'RobotoFlex';
  static const List<FontVariation> expandedLight = [
    FontVariation('wdth', 135),
    FontVariation('wght', 300),
  ];
  static const List<FontVariation> expandedRegular = [
    FontVariation('wdth', 135),
    FontVariation('wght', 400),
  ];
  static const List<FontVariation> medium = [
    FontVariation('wdth', 135),
    FontVariation('wght', 500),
  ];

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.softGrey,
      surface: AppColors.white,
      error: AppColors.error,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.white,
      textColor: AppColors.black,
      inputFillColor: AppColors.softGrey,
      dividerColor: AppColors.lightGrey,
      modalBorderColor: AppColors.softGrey,
      priceTagStartColor: const Color(0xFF4F4938),
      priceTagEndColor: const Color(0xFF7B704F),
      priceTagBorderColor: const Color(0x33251F15),
      priceTagTextColor: AppColors.white.withValues(alpha: 0.96),
      priceTagCurrencyColor: AppColors.white.withValues(alpha: 0.72),
      successColor: AppColors.success,
      shadowColor: AppColors.black.withValues(alpha: 0.22),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primary,
      secondary: AppColors.softGrey,
      surface: AppColors.darkSurface,
      error: AppColors.error,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      textColor: AppColors.white,
      inputFillColor: AppColors.darkSurface,
      dividerColor: AppColors.primary,
      modalBorderColor: const Color(0xFF343434),
      priceTagStartColor: const Color(0xFFE2DECF),
      priceTagEndColor: const Color(0xFFAFA582),
      priceTagBorderColor: const Color(0x99D8D0B8),
      priceTagTextColor: const Color(0xFF242118),
      priceTagCurrencyColor: const Color(0xB3242118),
      successColor: const Color(0xFF7BC47F),
      shadowColor: AppColors.black.withValues(alpha: 0.55),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color textColor,
    required Color inputFillColor,
    required Color dividerColor,
    required Color modalBorderColor,
    required Color priceTagStartColor,
    required Color priceTagEndColor,
    required Color priceTagBorderColor,
    required Color priceTagTextColor,
    required Color priceTagCurrencyColor,
    required Color successColor,
    required Color shadowColor,
  }) {
    final textTheme = _textTheme(textColor);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      extensions: [
        AppThemeColors(
          modalBorderColor: modalBorderColor,
          priceTagStartColor: priceTagStartColor,
          priceTagEndColor: priceTagEndColor,
          priceTagBorderColor: priceTagBorderColor,
          priceTagTextColor: priceTagTextColor,
          priceTagCurrencyColor: priceTagCurrencyColor,
          successColor: successColor,
        ),
      ],
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: textColor,
        titleTextStyle: textTheme.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonStyle(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          shadowColor: shadowColor,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(
          backgroundColor: AppColors.softGrey,
          foregroundColor: AppColors.black,
          shadowColor: shadowColor,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            _buttonStyle(
              backgroundColor: AppColors.softGrey,
              foregroundColor: AppColors.black,
              shadowColor: shadowColor,
            ).copyWith(
              side: WidgetStateProperty.all(
                const BorderSide(color: AppColors.primary, width: 1),
              ),
            ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: _inputBorder(AppColors.transparent),
        enabledBorder: _inputBorder(AppColors.transparent),
        focusedBorder: _inputBorder(AppColors.primary),
        errorBorder: _inputBorder(colorScheme.error),
        focusedErrorBorder: _inputBorder(colorScheme.error),
        labelStyle: textTheme.bodySmall,
        hintStyle: textTheme.bodySmall?.copyWith(
          color: textColor.withValues(alpha: 0.55),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
          fontVariations: medium,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        color: colorScheme.surface,
        shadowColor: shadowColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dividerTheme: DividerThemeData(color: dividerColor, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.softGrey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary.withValues(alpha: 0.35);
          }
          return AppColors.lightGrey.withValues(alpha: 0.55);
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }

  static TextTheme _textTheme(Color color) {
    const baseStyle = TextStyle(fontFamily: fontFamily, letterSpacing: 0);

    return TextTheme(
      displayLarge: baseStyle.copyWith(
        color: color,
        fontSize: 42,
        fontVariations: expandedLight,
      ),
      headlineLarge: baseStyle.copyWith(
        color: color,
        fontSize: 30,
        fontVariations: expandedRegular,
      ),
      titleLarge: baseStyle.copyWith(
        color: color,
        fontSize: 22,
        fontVariations: expandedRegular,
      ),
      titleMedium: baseStyle.copyWith(
        color: color,
        fontSize: 18,
        fontVariations: expandedRegular,
      ),
      bodyLarge: baseStyle.copyWith(
        color: color,
        fontSize: 16,
        fontVariations: expandedLight,
      ),
      bodyMedium: baseStyle.copyWith(
        color: color,
        fontSize: 14,
        fontVariations: expandedLight,
      ),
      bodySmall: baseStyle.copyWith(
        color: color,
        fontSize: 12,
        fontVariations: expandedLight,
      ),
      labelLarge: baseStyle.copyWith(
        color: color,
        fontSize: 14,
        fontVariations: expandedRegular,
      ),
      labelMedium: baseStyle.copyWith(
        color: color,
        fontSize: 12,
        fontVariations: expandedLight,
      ),
    );
  }

  static ButtonStyle _buttonStyle({
    required Color backgroundColor,
    required Color foregroundColor,
    required Color shadowColor,
  }) {
    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size(132, 44)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return 0;
        if (states.contains(WidgetState.pressed)) return 2;
        return 6;
      }),
      shadowColor: WidgetStateProperty.all(shadowColor),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.softGrey;
        }
        return backgroundColor;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.black.withValues(alpha: 0.45);
        }
        return foregroundColor;
      }),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          letterSpacing: 0,
          fontVariations: expandedRegular,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: 1),
    );
  }
}
