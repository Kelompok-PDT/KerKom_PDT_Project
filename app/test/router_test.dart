import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/app.dart';
import 'package:hello_monday/core/api/admin_products_repository.dart';
import 'package:hello_monday/core/api/product.dart';
import 'package:hello_monday/core/api/products_repository.dart';
import 'package:hello_monday/core/auth/auth_controller.dart';
import 'package:hello_monday/core/auth/token_storage.dart';
import 'package:hello_monday/core/router/app_router.dart';
import 'package:hello_monday/core/theme/app_theme.dart';

const _tee = Product(
  id: 1,
  slug: 'a-tee',
  name: 'A Tee',
  description: '',
  price: 149000,
  collection: 'Drop 01',
  sizes: ['M'],
  images: [],
);

/// Returns one product without touching the network.
class _FakeProductsRepository extends ProductsRepository {
  _FakeProductsRepository() : super(Dio());

  @override
  Future<List<Product>> fetchAll() async => const [_tee];
}

class _FakeAdminRepository extends AdminProductsRepository {
  _FakeAdminRepository() : super(Dio());

  @override
  Future<List<Product>> fetchAll() async => const [_tee];
}

Future<ProviderContainer> _pumpApp(WidgetTester tester, {String? token}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(MemoryTokenStorage(token)),
        productsRepositoryProvider.overrideWithValue(_FakeProductsRepository()),
        adminProductsRepositoryProvider.overrideWithValue(
          _FakeAdminRepository(),
        ),
      ],
      child: const HelloMondayApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

void main() {
  testWidgets('the public routes resolve', (tester) async {
    final router = createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(
            _FakeProductsRepository(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router, theme: buildAppTheme()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('LIHAT KATALOG'), findsOneWidget);

    router.go('/katalog');
    await tester.pumpAndSettle();
    expect(find.text('A TEE'), findsOneWidget);

    router.go('/about-us');
    await tester.pumpAndSettle();
    expect(find.text('VISI'), findsOneWidget);
    expect(find.text('MISI'), findsOneWidget);

    router.go('/produk/a-tee');
    await tester.pumpAndSettle();
    expect(find.text('A TEE'), findsOneWidget);
    expect(find.text('CHAT WHATSAPP'), findsOneWidget);

    router.go('/nope');
    await tester.pumpAndSettle();
    expect(find.text('404'), findsOneWidget);
  });

  testWidgets('an unknown slug reports the product is gone', (tester) async {
    final router = createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(
            _FakeProductsRepository(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router, theme: buildAppTheme()),
      ),
    );

    router.go('/produk/tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('PRODUK TIDAK DITEMUKAN'), findsOneWidget);
  });

  test('adminRedirect guards /admin and hides the login page from admins', () {
    String? go(bool loggedIn, String path) =>
        adminRedirect(loggedIn: loggedIn, path: path);

    expect(go(false, '/'), isNull);
    expect(go(false, '/katalog'), isNull);
    expect(go(false, '/admin'), '/admin/login');
    expect(go(false, '/admin/produk/baru'), '/admin/login');
    expect(go(false, '/admin/login'), isNull);
    expect(go(true, '/admin'), isNull);
    expect(go(true, '/admin/produk'), isNull);
    expect(go(true, '/admin/login'), '/admin');
  });

  testWidgets('a logged-out visitor to /admin lands on the login page', (
    tester,
  ) async {
    final container = await _pumpApp(tester);

    container.read(routerProvider).go('/admin');
    await tester.pumpAndSettle();

    expect(find.text('MASUK'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('a logged-in admin sees the dashboard, and logout leaves it', (
    tester,
  ) async {
    final container = await _pumpApp(tester, token: 'token');

    container.read(routerProvider).go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('A Tee'), findsOneWidget);

    await container.read(authControllerProvider.notifier).logout();
    await tester.pumpAndSettle();
    expect(find.text('MASUK'), findsOneWidget);
  });
}
