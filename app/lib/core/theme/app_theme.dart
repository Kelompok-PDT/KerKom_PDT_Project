import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

const _display = 'ArchivoNarrow';
const _body = 'Inter';

/// Hairline normally, 2 px when focus lands on it. The border sits inside the
/// box, so the button does not shift.
WidgetStateProperty<BorderSide> _edge(Color color) {
  return WidgetStateProperty.resolveWith((states) {
    final focused = states.contains(WidgetState.focused);
    return BorderSide(color: color, width: focused ? 2 : 1);
  });
}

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
    materialTapTargetSize: MaterialTapTargetSize.padded,
    hoverColor: AppColors.surfaceRaised,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: AppColors.surfaceRaised,
      selectionHandleColor: AppColors.ink,
    ),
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
    // 48 px, 1 px black border, 2 px inner rule on focus, square. The label
    // sits above the field, so a floating label is only a fallback here.
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.lineStrong),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.lineStrong),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.lineStrong, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.dangerInk),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.dangerInk, width: 2),
      ),
      disabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.line),
      ),
      labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.inkMuted),
      floatingLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.ink),
      hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.inkFaint),
      helperStyle: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
      errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.dangerInk),
      counterStyle: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
      prefixIconColor: AppColors.inkMuted,
      suffixIconColor: AppColors.inkMuted,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        side: _edge(AppColors.lineStrong),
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
        side: _edge(AppColors.lineStrong),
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
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        side: _edge(AppColors.lineStrong),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.inkFaint;
          }
          return AppColors.ink;
        }),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.lineStrong),
      ),
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: AppColors.ink),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.ink,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.line),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.surface
            : AppColors.inkMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.ink
            : AppColors.surfaceRaised;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.lineStrong
            : AppColors.line;
      }),
      trackOutlineWidth: const WidgetStatePropertyAll(1),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    // The loading line is 1 px of black; there is no spinner in this design.
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.ink,
      linearTrackColor: AppColors.surfaceRaised,
      linearMinHeight: 1,
      circularTrackColor: AppColors.surfaceRaised,
      borderRadius: BorderRadius.zero,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.surface,
      ),
      actionTextColor: AppColors.surface,
      behavior: SnackBarBehavior.fixed,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: const BoxDecoration(color: AppColors.ink),
      textStyle: textTheme.bodySmall?.copyWith(color: AppColors.surface),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      waitDuration: const Duration(milliseconds: 400),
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
