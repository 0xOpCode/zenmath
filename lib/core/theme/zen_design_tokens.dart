import 'package:flutter/material.dart';

class ZenDesignTokens extends ThemeExtension<ZenDesignTokens> {
  final Color background;
  final Color surfaceWarm;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceBright;
  final Color border;
  final Color borderStrong;
  final Color primary;
  final Color primaryDeep;
  final Color primaryMuted;
  final Color primarySubtle;
  final Color success;
  final Color successMuted;
  final Color error;
  final Color errorMuted;
  final Color textPrimary;
  final Color textSoft;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;
  final Color navBarSurface;
  final Color bandBackground;
  final Color bandText;
  final Color chartSecondary;
  final Color cactus;
  final Color heather;

  const ZenDesignTokens({
    required this.background,
    required this.surfaceWarm,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceBright,
    required this.border,
    required this.borderStrong,
    required this.primary,
    required this.primaryDeep,
    required this.primaryMuted,
    required this.primarySubtle,
    required this.success,
    required this.successMuted,
    required this.error,
    required this.errorMuted,
    required this.textPrimary,
    required this.textSoft,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.navBarSurface,
    required this.bandBackground,
    required this.bandText,
    required this.chartSecondary,
    required this.cactus,
    required this.heather,
  });

  @override
  ThemeExtension<ZenDesignTokens> copyWith({
    Color? background,
    Color? surfaceWarm,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceBright,
    Color? border,
    Color? borderStrong,
    Color? primary,
    Color? primaryDeep,
    Color? primaryMuted,
    Color? primarySubtle,
    Color? success,
    Color? successMuted,
    Color? error,
    Color? errorMuted,
    Color? textPrimary,
    Color? textSoft,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? navBarSurface,
    Color? bandBackground,
    Color? bandText,
    Color? chartSecondary,
    Color? cactus,
    Color? heather,
  }) {
    return ZenDesignTokens(
      background: background ?? this.background,
      surfaceWarm: surfaceWarm ?? this.surfaceWarm,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primaryMuted: primaryMuted ?? this.primaryMuted,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      success: success ?? this.success,
      successMuted: successMuted ?? this.successMuted,
      error: error ?? this.error,
      errorMuted: errorMuted ?? this.errorMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSoft: textSoft ?? this.textSoft,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      divider: divider ?? this.divider,
      navBarSurface: navBarSurface ?? this.navBarSurface,
      bandBackground: bandBackground ?? this.bandBackground,
      bandText: bandText ?? this.bandText,
      chartSecondary: chartSecondary ?? this.chartSecondary,
      cactus: cactus ?? this.cactus,
      heather: heather ?? this.heather,
    );
  }

  @override
  ThemeExtension<ZenDesignTokens> lerp(
      covariant ThemeExtension<ZenDesignTokens>? other, double t) {
    if (other is! ZenDesignTokens) return this;
    return ZenDesignTokens(
      background: Color.lerp(background, other.background, t)!,
      surfaceWarm: Color.lerp(surfaceWarm, other.surfaceWarm, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t)!,
      primaryMuted: Color.lerp(primaryMuted, other.primaryMuted, t)!,
      primarySubtle: Color.lerp(primarySubtle, other.primarySubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      successMuted: Color.lerp(successMuted, other.successMuted, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorMuted: Color.lerp(errorMuted, other.errorMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSoft: Color.lerp(textSoft, other.textSoft, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      navBarSurface: Color.lerp(navBarSurface, other.navBarSurface, t)!,
      bandBackground: Color.lerp(bandBackground, other.bandBackground, t)!,
      bandText: Color.lerp(bandText, other.bandText, t)!,
      chartSecondary: Color.lerp(chartSecondary, other.chartSecondary, t)!,
      cactus: Color.lerp(cactus, other.cactus, t)!,
      heather: Color.lerp(heather, other.heather, t)!,
    );
  }
}
