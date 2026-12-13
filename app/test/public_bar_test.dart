import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/theme/app_theme.dart';
import 'package:hello_monday/core/widgets/public_bar.dart';

void main() {
  // A router is deliberately absent: every page test pumps like this, so the
  // bar has to render without one.
  Widget bar(String location) => MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(appBar: PublicBar(location: location)),
      );

  void size(WidgetTester tester, double width) {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the wordmark sits over the menu, and the current page is '
      'bold and underlined', (tester) async {
    size(tester, 1200);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(bar('/katalog'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Hello Monday'), findsOneWidget);
    for (final label in ['HOME', 'LATEST DROP', 'COLLECTIONS', 'ABOUT US']) {
      expect(find.text(label), findsOneWidget);
    }

    TextStyle styleOf(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style;

    expect(styleOf('COLLECTIONS').fontWeight, FontWeight.w700);
    expect(styleOf('COLLECTIONS').decoration, TextDecoration.underline);
    expect(styleOf('HOME').fontWeight, FontWeight.w400);
    expect(styleOf('HOME').decoration, TextDecoration.none);

    semantics.dispose();
  });

  testWidgets('below 900 px the links move into a full-screen panel',
      (tester) async {
    size(tester, 400);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(bar('/'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsNothing);
    expect(find.bySemanticsLabel('Hello Monday'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('POLICY'), findsOneWidget);

    await tester.tap(find.text('ABOUT US'));
    await tester.pumpAndSettle();
    // No router: the tap must close the panel rather than throw.
    expect(find.text('ABOUT US'), findsNothing);

    semantics.dispose();
  });

  testWidgets('Escape closes the panel, as the close icon does', (tester) async {
    size(tester, 400);

    await tester.pumpWidget(bar('/'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup menu'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsNothing);
  });
}
