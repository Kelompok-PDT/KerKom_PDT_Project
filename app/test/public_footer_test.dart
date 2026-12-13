import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/theme/app_theme.dart';
import 'package:hello_monday/core/widgets/public_footer.dart';

void main() {
  // No router, like every other page test: the footer's legal links have to
  // render and tap without one.
  Widget footer() => MaterialApp(
    theme: buildAppTheme(),
    home: const Scaffold(body: SingleChildScrollView(child: PublicFooter())),
  );

  void size(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const channels = ['Instagram', 'TikTok', 'Shopee', 'Tokopedia', 'WhatsApp'];

  testWidgets('both columns carry the brand, the channels, and the legal row', (
    tester,
  ) async {
    size(tester, const Size(1200, 1400));

    await tester.pumpWidget(footer());
    await tester.pumpAndSettle();

    for (final label in [
      'Store location:',
      'Follow us more on',
      'Contact',
      'Terms & Conditions',
      'Privacy Policy',
      PublicFooter.address,
      'Copyright © 2026 Hello Monday, All rights reserved.',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.byTooltip('Email'), findsOneWidget);
    for (final label in channels) {
      expect(find.byTooltip(label), findsOneWidget, reason: label);
    }

    // The wordmark is recoloured, not replaced: one asset, 30 px tall.
    final wordmark = find.byWidgetPredicate(
      (w) =>
          w is Image && w.height == 30 && w.colorBlendMode == BlendMode.srcIn,
    );
    expect(wordmark, findsOneWidget);

    // Every icon is a 48 px tall target; the Tokopedia wordmark is wider so
    // its 4.5:1 lockup stays legible.
    for (final label in [...channels, 'Email']) {
      final size = tester.getSize(find.byTooltip(label));
      expect(size.height, 48, reason: label);
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
    }
    expect(
      tester.getSize(find.byTooltip('Tokopedia')).width,
      greaterThan(tester.getSize(find.byTooltip('Shopee')).width),
    );

    // Wide: brand left of the channels, copyright left of the legal links.
    expect(
      tester.getTopLeft(find.text('Store location:')).dx,
      lessThan(tester.getTopLeft(find.text('Follow us more on')).dx),
    );
    expect(
      tester.getCenter(find.textContaining('Copyright')).dx,
      lessThan(tester.getCenter(find.text('Privacy Policy')).dx),
    );
  });

  testWidgets('below 900 px the footer stacks instead of squeezing', (
    tester,
  ) async {
    size(tester, const Size(400, 900));

    await tester.pumpWidget(footer());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Follow us more on')).dy,
      greaterThan(tester.getTopLeft(find.text(PublicFooter.address)).dy),
    );
    expect(
      tester.getTopLeft(find.text('Terms & Conditions')).dy,
      greaterThan(tester.getTopLeft(find.textContaining('Copyright')).dy),
    );
  });

  testWidgets('the legal links tap without a router', (tester) async {
    size(tester, const Size(1200, 1400));

    await tester.pumpWidget(footer());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
