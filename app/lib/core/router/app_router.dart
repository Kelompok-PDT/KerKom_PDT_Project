import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/about_page.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/admin/dashboard_page.dart';
import '../../features/admin/login_page.dart';
import '../../features/admin/product_form_page.dart';
import '../../features/admin/products_page.dart';
import '../../features/catalog/catalog_page.dart';
import '../../features/landing/landing_page.dart';
import '../../features/policy/policy_page.dart';
import '../../features/product/product_page.dart';
import '../auth/auth_controller.dart';

/// Where a visitor must go before seeing [path], or `null` to let them through.
///
/// Everything under `/admin` except the login page needs a token. A logged-in
/// admin has no business on the login page, so it bounces to the dashboard.
String? adminRedirect({required bool loggedIn, required String path}) {
  final inAdmin = path == '/admin' || path.startsWith('/admin/');
  if (!inAdmin) return null;
  if (path == '/admin/login') return loggedIn ? '/admin' : null;
  return loggedIn ? null : '/admin/login';
}

GoRouter createRouter({
  GoRouterRedirect? redirect,
  Listenable? refreshListenable,
}) {
  return GoRouter(
    // No `initialLocation`: go_router falls back to the platform's route, so a
    // deep link like `/katalog` opens the catalog instead of the landing page.
    redirect: redirect,
    refreshListenable: refreshListenable,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const LandingPage()),
      GoRoute(path: '/katalog', builder: (_, _) => const CatalogPage()),
      GoRoute(path: '/about-us', builder: (_, _) => const AboutPage()),
      GoRoute(path: '/policy', builder: (_, _) => const PolicyPage()),
      GoRoute(
        path: '/produk/:slug',
        builder: (_, state) => ProductPage(slug: state.pathParameters['slug']!),
      ),
      GoRoute(path: '/admin/login', builder: (_, _) => const LoginPage()),
      ShellRoute(
        builder: (_, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/admin', builder: (_, _) => const DashboardPage()),
          GoRoute(
            path: '/admin/produk',
            builder: (_, state) => ProductsPage(
              // A form hands its save confirmation over as `extra`.
              notice: state.extra is String ? state.extra as String : null,
            ),
          ),
          // Must come before `:id`, or "baru" would be read as an id.
          GoRoute(
            path: '/admin/produk/baru',
            builder: (_, _) => const ProductFormPage(),
          ),
          GoRoute(
            path: '/admin/produk/:id',
            builder: (_, state) => ProductFormPage(
              productId: int.tryParse(state.pathParameters['id']!),
              isEdit: true,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => _NotFoundPage(location: state.uri.toString()),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  // GoRouter re-runs `redirect` whenever this notifier changes, so logging in
  // or out moves the person without any widget calling `context.go`.
  final authChanged = ValueNotifier<String?>(ref.read(authControllerProvider));
  ref.listen(authControllerProvider, (_, token) => authChanged.value = token);

  final router = createRouter(
    refreshListenable: authChanged,
    redirect: (_, state) => adminRedirect(
      loggedIn: ref.read(authControllerProvider) != null,
      path: state.uri.path,
    ),
  );
  ref.onDispose(() {
    router.dispose();
    authChanged.dispose();
  });
  return router;
});

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('HELLO MONDAY')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('404', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(location, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go('/'),
              child: const Text('KE BERANDA'),
            ),
          ],
        ),
      ),
    );
  }
}
