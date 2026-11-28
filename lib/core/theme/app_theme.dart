import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'zen_colors.dart';
import 'zen_typography.dart';
import 'zen_design_tokens.dart';

class AppTheme {
  static final _darkTokens = ZenDesignTokens(
    background: ZenColors.backgroundDark,
    surfaceWarm: ZenColors.surfaceWarmDark,
    surface: ZenColors.surfaceDark,
    surfaceVariant: ZenColors.surfaceVariantDark,
    surfaceBright: ZenColors.surfaceBrightDark,
    border: ZenColors.borderDark,
    borderStrong: ZenColors.borderStrongDark,
    primary: ZenColors.primaryDark,
    primaryDeep: ZenColors.primaryDeepDark,
    primaryMuted: ZenColors.primaryMutedDark,
    primarySubtle: ZenColors.primaryDark.withOpacity(0.16),
    success: ZenColors.successDark,
    successMuted: ZenColors.successMutedDark,
    error: ZenColors.errorDark,
    errorMuted: ZenColors.errorDark.withOpacity(0.16),
    textPrimary: ZenColors.textPrimaryDark,
    textSoft: ZenColors.textSoftDark,
    textSecondary: ZenColors.textSecondaryDark,
    textTertiary: ZenColors.textTertiaryDark,
    divider: ZenColors.borderDark,
    navBarSurface: ZenColors.navBarSurfaceDark,
    bandBackground: ZenColors.bandBackgroundDark,
    bandText: ZenColors.bandTextDark,
    chartSecondary: ZenColors.chartSecondaryDark,
    cactus: ZenColors.cactusDark,
    heather: ZenColors.heatherDark,
  );

  static final _lightTokens = ZenDesignTokens(
    background: ZenColors.backgroundLight,
    surfaceWarm: ZenColors.surfaceWarmLight,
    surface: ZenColors.surfaceLight,
    surfaceVariant: ZenColors.surfaceVariantLight,
    surfaceBright: ZenColors.surfaceBrightLight,
    border: ZenColors.borderLight,
    borderStrong: ZenColors.borderStrongLight,
    primary: ZenColors.primaryLight,
    primaryDeep: ZenColors.primaryDeepLight,
    primaryMuted: ZenColors.primaryMutedLight,
    primarySubtle: ZenColors.primaryLight.withOpacity(0.12),
    success: ZenColors.successLight,
    successMuted: ZenColors.successMutedLight,
    error: ZenColors.errorLight,
    errorMuted: ZenColors.errorLight.withOpacity(0.12),
    textPrimary: ZenColors.textPrimaryLight,
    textSoft: ZenColors.textSoftLight,
    textSecondary: ZenColors.textSecondaryLight,
    textTertiary: ZenColors.textTertiaryLight,
    divider: ZenColors.borderLight,
    navBarSurface: ZenColors.navBarSurfaceLight,
    bandBackground: ZenColors.bandBackgroundLight,
    bandText: ZenColors.bandTextLight,
    chartSecondary: ZenColors.chartSecondaryLight,
    cactus: ZenColors.cactusLight,
    heather: ZenColors.heatherLight,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'PlusJakartaSans',
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      scaffoldBackgroundColor: _darkTokens.background,
      primaryColor: _darkTokens.primary,
      dividerColor: _darkTokens.border,
      colorScheme: ColorScheme.dark(
        primary: _darkTokens.primary,
        secondary: _darkTokens.success,
        surface: _darkTokens.surface,
        error: _darkTokens.error,
        onPrimary: _darkTokens.background,
        onSurface: _darkTokens.textPrimary,
      ),
      textTheme: ZenTypography.getTextTheme(
        _darkTokens.textPrimary,
        _darkTokens.textSecondary,
        _darkTokens.textTertiary,
      ),
      extensions: [_darkTokens],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: _darkTokens.textPrimary),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'PlusJakartaSans',
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      scaffoldBackgroundColor: _lightTokens.background,
      primaryColor: _lightTokens.primary,
      dividerColor: _lightTokens.border,
      colorScheme: ColorScheme.light(
        primary: _lightTokens.primary,
        secondary: _lightTokens.success,
        surface: _lightTokens.surface,
        error: _lightTokens.error,
        onPrimary: _lightTokens.background,
        onSurface: _lightTokens.textPrimary,
      ),
      textTheme: ZenTypography.getTextTheme(
        _lightTokens.textPrimary,
        _lightTokens.textSecondary,
        _lightTokens.textTertiary,
      ),
      extensions: [_lightTokens],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: _lightTokens.textPrimary),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
    );
  }
}
