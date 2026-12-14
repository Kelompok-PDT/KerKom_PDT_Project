import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/config/app_config.dart';
import 'package:hello_monday/core/theme/app_colors.dart';
import 'package:hello_monday/core/theme/app_spacing.dart';
import 'package:hello_monday/core/theme/app_theme.dart';

void main() {
  final theme = buildAppTheme();

  test('palette mengikuti ui-context', () {
    expect(theme.colorScheme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, AppColors.ink);
    expect(theme.colorScheme.surface, AppColors.surface);
    expect(theme.scaffoldBackgroundColor, AppColors.surface);
    expect(theme.extension<AppPalette>()!.orchid, AppColors.orchid);
  });

  test('tipografi memakai Archivo Narrow dan Inter', () {
    expect(theme.textTheme.displayLarge!.fontFamily, 'ArchivoNarrow');
    expect(theme.textTheme.displayLarge!.fontSize, 80);
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
    expect(theme.textTheme.labelLarge!.fontFamily, 'Inter');
  });

  test('sudut dan elevasi nol', () {
    final card = theme.cardTheme;
    expect(card.elevation, 0);
    expect(
      (card.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.zero,
    );
    expect(
      (theme.filledButtonTheme.style!.shape!.resolve({})!
              as RoundedRectangleBorder)
          .borderRadius,
      BorderRadius.zero,
    );
    expect(theme.appBarTheme.elevation, 0);
  });

  test('komponen mengikuti ui-context', () {
    final input = theme.inputDecorationTheme;
    expect(input.border, isA<OutlineInputBorder>());
    expect(input.filled, isTrue);
    expect((input.focusedBorder! as OutlineInputBorder).borderSide.width, 2);
    expect(input.floatingLabelStyle!.fontFamily, 'Inter');
    expect(input.floatingLabelStyle!.fontSize, 12);

    expect(theme.snackBarTheme.behavior, SnackBarBehavior.fixed);
    expect(theme.dialogTheme.backgroundColor, AppColors.surface);
    expect(theme.progressIndicatorTheme.linearMinHeight, 1);
    expect(
      theme.switchTheme.thumbColor!.resolve({WidgetState.selected}),
      AppColors.surface,
    );
    expect(
      theme.switchTheme.trackColor!.resolve({WidgetState.selected}),
      AppColors.ink,
    );
  });

  test('skala spasi ui-context', () {
    expect(
      [
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.section,
        AppSpacing.band,
      ],
      [4, 8, 12, 16, 24, 32, 48, 64],
    );
  });

  test('debug tanpa dart-define memakai API lokal', () {
    // Desktop/web dev talks to localhost; the Android emulator reaches this
    // machine's loopback through its 10.0.2.2 alias.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(
      RequestOptions(path: '/api/products', baseUrl: AppConfig.apiBaseUrl)
          .uri
          .toString(),
      'http://localhost:3000/api/products',
    );

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(AppConfig.apiBaseUrl, 'http://10.0.2.2:3000');

    debugDefaultTargetPlatformOverride = null;
  });

  test('lima font ada di disk', () {
    for (final name in [
      'ArchivoNarrow-Medium.ttf',
      'ArchivoNarrow-Bold.ttf',
      'Inter-Regular.ttf',
      'Inter-Medium.ttf',
      'Inter-Bold.ttf',
    ]) {
      expect(File('assets/fonts/$name').existsSync(), isTrue, reason: name);
    }
  });
}