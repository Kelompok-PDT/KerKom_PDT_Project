import 'package:flutter/material.dart';

/// Raw palette from `.agents/context/ui-context.md`.
/// Widgets never read these — they read `ColorScheme` or `AppPalette`.
abstract final class AppColors {
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSunken = Color(0xFFF4F4F2);
  static const surfaceRaised = Color(0xFFE9E9E6);
  static const line = Color(0xFFD9D9D5);
  static const lineStrong = Color(0xFF0B0B09);
  static const ink = Color(0xFF0B0B09);
  static const inkMuted = Color(0xFF5A5A57);
  static const inkFaint = Color(0xFF8E8E8A);
  static const orchid = Color(0xFF8A4A9C);
  static const hazard = Color(0xFFFF1E1E);
  static const dangerInk = Color(0xFFC81E1E);
  static const successInk = Color(0xFF0F6B3F);
  static const warningInk = Color(0xFF7A4F00);
}

/// Roles Material's [ColorScheme] has no slot for.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.surfaceSunken,
    required this.surfaceRaised,
    required this.inkFaint,
    required this.orchid,
    required this.hazard,
    required this.successInk,
    required this.warningInk,
  });

  static const light = AppPalette(
    surfaceSunken: AppColors.surfaceSunken,
    surfaceRaised: AppColors.surfaceRaised,
    inkFaint: AppColors.inkFaint,
    orchid: AppColors.orchid,
    hazard: AppColors.hazard,
    successInk: AppColors.successInk,
    warningInk: AppColors.warningInk,
  );

  final Color surfaceSunken;
  final Color surfaceRaised;
  final Color inkFaint;
  final Color orchid;
  final Color hazard;
  final Color successInk;
  final Color warningInk;

  @override
  AppPalette copyWith({
    Color? surfaceSunken,
    Color? surfaceRaised,
    Color? inkFaint,
    Color? orchid,
    Color? hazard,
    Color? successInk,
    Color? warningInk,
  }) {
    return AppPalette(
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      inkFaint: inkFaint ?? this.inkFaint,
      orchid: orchid ?? this.orchid,
      hazard: hazard ?? this.hazard,
      successInk: successInk ?? this.successInk,
      warningInk: warningInk ?? this.warningInk,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      orchid: Color.lerp(orchid, other.orchid, t)!,
      hazard: Color.lerp(hazard, other.hazard, t)!,
      successInk: Color.lerp(successInk, other.successInk, t)!,
      warningInk: Color.lerp(warningInk, other.warningInk, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
