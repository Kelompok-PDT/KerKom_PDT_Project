import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_page.dart';
import '../../features/catalog/catalog_page.dart';
import '../../features/landing/landing_page.dart';
import '../../features/product/product_page.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const LandingPage()),
      GoRoute(path: '/katalog', builder: (_, _) => const CatalogPage()),
      GoRoute(
        path: '/produk/:slug',
        builder: (_, state) => ProductPage(slug: state.pathParameters['slug']!),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminPage()),
    ],
    errorBuilder: (_, state) => _NotFoundPage(location: state.uri.toString()),
  );
}

final routerProvider = Provider<GoRouter>((ref) => createRouter());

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