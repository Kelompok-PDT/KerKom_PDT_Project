import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_monday/core/api/product.dart';
import 'package:hello_monday/core/api/products_repository.dart';
import 'package:hello_monday/core/theme/app_theme.dart';
import 'package:hello_monday/core/widgets/public_footer.dart';
import 'package:hello_monday/features/landing/landing_page.dart';

void main() {
  testWidgets('LATEST DROP and CONTACT scroll their regions into view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [GoRoute(path: '/', builder: (_, _) => const LandingPage())],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(_EmptyProducts()),
        ],
        child: MaterialApp.router(routerConfig: router, theme: buildAppTheme()),
      ),
    );
    await tester.pumpAndSettle();

    // The page's own scroll view: first vertical Scrollable in tree order —
    // the banner PageView is horizontal and the product GridView is nested.
    final page = find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first;
    double pixels() => tester.state<ScrollableState>(page).position.pixels;

    expect(pixels(), 0);

    router.go('/?section=latest-drop&tap=1');
    await tester.pumpAndSettle();
    expect(pixels(), greaterThan(0));

    // Back to the top: the second tap has a new counter, so it scrolls again.
    tester.state<ScrollableState>(page).position.jumpTo(0);
    await tester.pumpAndSettle();
    router.go('/?section=latest-drop&tap=2');
    await tester.pumpAndSettle();
    expect(pixels(), greaterThan(0));

    // CONTACT is a section hint too: it lands on the footer, not WhatsApp.
    tester.state<ScrollableState>(page).position.jumpTo(0);
    await tester.pumpAndSettle();
    router.go('/?section=contact&tap=3');
    await tester.pumpAndSettle();
    expect(pixels(), greaterThan(0));
    // The page cannot scroll past its end, so a footer shorter than the
    // viewport parks at the bottom edge; either way it is fully on screen.
    final footer = tester.getRect(find.byType(PublicFooter));
    expect(footer.top, lessThan(800));
    expect(footer.bottom, lessThan(801));
  });
}

class _EmptyProducts extends ProductsRepository {
  _EmptyProducts() : super(Dio());

  @override
  Future<List<Product>> fetchAll() async => const [];
}
