import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/router/app_router.dart';
import 'package:hello_monday/core/theme/app_theme.dart';

void main() {
  testWidgets('the four routes resolve', (tester) async {
    final router = createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: buildAppTheme()),
    );
    await tester.pumpAndSettle();
    expect(find.text('LANDING'), findsOneWidget);

    router.go('/katalog');
    await tester.pumpAndSettle();
    expect(find.text('KATALOG'), findsWidgets);

    router.go('/produk/wish-me-luck-tee');
    await tester.pumpAndSettle();
    expect(find.text('wish-me-luck-tee'), findsOneWidget);

    router.go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('ADMIN'), findsWidgets);

    router.go('/nope');
    await tester.pumpAndSettle();
    expect(find.text('404'), findsOneWidget);
  });
}
