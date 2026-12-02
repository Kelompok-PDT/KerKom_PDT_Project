import 'package:flutter/material.dart';

import 'app_colors.dart';

const _display = 'ArchivoNarrow';
const _body = 'Inter';

ThemeData buildAppTheme() {
  final textTheme = const TextTheme(
    // Archivo Narrow — display, headings, product names.
    displayLarge: TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 80,
      height: 1.05,
      letterSpacing: -1.6,
    ),
    displayMedium: TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 48,
      height: 1.0833,
      letterSpacing: -0.5,
    ),
    headlineLarge: TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 32,
      height: 1.125,
      letterSpacing: -0.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 28,
      height: 1.1429,
    ),
    titleLarge: TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      height: 1.2,
      letterSpacing: 0.2,
    ),
    // Inter — body, labels, table chrome.
    bodyLarge: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w400,
      fontSize: 16,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 1.4286,
      letterSpacing: 0.14,
    ),
    bodySmall: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.3333,
      letterSpacing: 0.24,
    ),
    labelLarge: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w700,
      fontSize: 14,
      height: 1.1429,
      letterSpacing: 1.12,
    ),
    labelMedium: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w700,
      fontSize: 12,
      height: 1.1667,
      letterSpacing: 1.2,
    ),
    labelSmall: TextStyle(
      fontFamily: _body,
      fontWeight: FontWeight.w700,
      fontSize: 10,
      height: 1.2,
      letterSpacing: 1.2,
    ),
  );

  const scheme = ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.surface,
    secondary: AppColors.ink,
    onSecondary: AppColors.surface,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkMuted,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    error: AppColors.dangerInk,
    onError: AppColors.surface,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.surface,
    textTheme: textTheme,
    extensions: const [AppPalette.light],
    visualDensity: VisualDensity.standard,
    appBarTheme: const AppBarTheme(
      toolbarHeight: 56,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _body,
        fontWeight: FontWeight.w700,
        fontSize: 14,
        height: 1.1429,
        letterSpacing: 1.12,
        color: AppColors.ink,
      ),
      shape: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.lineStrong),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        // Inverts on hover: fill flips to white, text and border stay black.
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceRaised;
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.surface;
          }
          return AppColors.ink;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.inkFaint;
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.ink;
          }
          return AppColors.surface;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.lineStrong),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        // The inverse of the primary button.
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.ink;
          }
          return AppColors.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.inkFaint;
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.surface;
          }
          return AppColors.ink;
        }),
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.lineStrong),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
  );
}
