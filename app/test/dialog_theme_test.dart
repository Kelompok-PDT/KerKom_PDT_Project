import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/theme/app_colors.dart';
import 'package:hello_monday/core/theme/app_theme.dart';

void main() {
  test('dialog title and content text stay visible on the white surface', () {
    final dialog = buildAppTheme().dialogTheme;

    expect(dialog.titleTextStyle?.color, AppColors.ink);
    expect(dialog.contentTextStyle?.color, AppColors.ink);
  });
}
