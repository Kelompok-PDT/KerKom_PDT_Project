import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/api/product.dart';
import 'package:hello_monday/core/api/products_repository.dart';
import 'package:hello_monday/core/theme/app_theme.dart';
import 'package:hello_monday/core/widgets/public_band.dart';
import 'package:hello_monday/features/landing/landing_page.dart';

void main() {
  // The banner keeps its full 3:4 height, so the indicators sit below a phone
  // viewport; give the test a surface tall enough to reach them.
  void tallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the banner dots page the carousel', (tester) async {
    tallSurface(tester);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(_EmptyProducts()),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: const LandingPage()),
      ),
    );
    await tester.pumpAndSettle();

    final pages = tester.widget<PageView>(find.byType(PageView));
    expect(pages.controller!.page, 0);

    await tester.tap(find.bySemanticsLabel('Banner 2 dari 5'));
    await tester.pumpAndSettle();
    expect(pages.controller!.page, 1);

    await tester.tap(find.bySemanticsLabel('Banner 5 dari 5'));
    await tester.pumpAndSettle();
    expect(pages.controller!.page, 4);

    semantics.dispose();
  });

  testWidgets('the latest drop strip lists the newest products', (tester) async {
    tallSurface(tester);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(_OneProduct()),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: const LandingPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Scope to the strip: the navbar carries the same label.
    expect(
      find.descendant(
        of: find.byType(PublicBand),
        matching: find.text('LATEST DROP'),
      ),
      findsOneWidget,
    );
    expect(find.text('WISH ME LUCK TEE'), findsOneWidget);
    // The ABOUT copy moved to /about-us; the landing must not show it.
    expect(find.textContaining('brand baju'), findsNothing);

    // The strip sits under the banner, so the indicators stay tappable.
    final pages = tester.widget<PageView>(find.byType(PageView));
    await tester.tap(find.bySemanticsLabel('Banner 2 dari 5'));
    await tester.pumpAndSettle();
    expect(pages.controller!.page, 1);

    semantics.dispose();
  });

  testWidgets('a horizontal drag swipes to the next banner', (tester) async {
    tallSurface(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(_EmptyProducts()),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: const LandingPage()),
      ),
    );
    await tester.pumpAndSettle();

    final pages = tester.widget<PageView>(find.byType(PageView));
    expect(pages.controller!.page, 0);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(pages.controller!.page, 1);

    await tester.drag(find.byType(PageView), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(pages.controller!.page, 0);
  });
}

class _EmptyProducts extends ProductsRepository {
  _EmptyProducts() : super(Dio());

  @override
  Future<List<Product>> fetchAll() async => const [];
}

class _OneProduct extends ProductsRepository {
  _OneProduct() : super(Dio());

  @override
  Future<List<Product>> fetchAll() async => const [
        Product(
          slug: 'wish-me-luck-tee',
          name: 'Wish Me Luck Tee',
          description: '',
          price: 149000,
          collection: 'Drop 01',
          sizes: ['M', 'L', 'XL'],
          images: [],
        ),
      ];
}
