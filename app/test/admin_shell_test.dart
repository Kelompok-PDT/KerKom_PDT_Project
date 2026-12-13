import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/auth/auth_controller.dart';
import 'package:hello_monday/core/theme/app_theme.dart';
import 'package:hello_monday/features/admin/admin_shell.dart';

void main() {
  // No router is pumped here: the labels and the panel must render regardless.
  Widget shell(String location) => ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AdminShell(location: location, child: const SizedBox()),
        ),
      );

  void size(WidgetTester tester, double width) {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('wide: the brand sits over the menu, and View Store / Log Out '
      'close the column', (tester) async {
    size(tester, 1200);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(shell('/admin'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Hello Monday'), findsOneWidget);
    for (final label in [
      'ADMIN PANEL',
      'DASHBOARD',
      'PRODUCT',
      'VIEW STORE',
      'LOG OUT',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    semantics.dispose();
  });

  testWidgets('narrow: the menu icon opens the full-screen panel, and Log Out '
      'clears the token', (tester) async {
    size(tester, 400);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const AdminShell(location: '/admin', child: SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DASHBOARD'), findsNothing);
    expect(find.text('ADMIN PANEL'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('DASHBOARD'), findsOneWidget);
    expect(find.text('LOG OUT'), findsOneWidget);

    await tester.tap(find.text('LOG OUT'));
    await tester.pumpAndSettle();
    expect(find.text('LOG OUT'), findsNothing);
    expect(container.read(authControllerProvider), isNull);
  });

  testWidgets('Escape closes the panel, as the close icon does',
      (tester) async {
    size(tester, 400);

    await tester.pumpWidget(shell('/admin/produk'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('PRODUCT'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('PRODUCT'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup menu'));
    await tester.pumpAndSettle();
    expect(find.text('PRODUCT'), findsNothing);
  });
}
