import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/admin_products_repository.dart';
import '../../core/api/api_error.dart';
import '../../core/api/product.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import 'admin_widgets.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(adminProductsProvider);

    return AdminScrollBody(
      title: 'Dashboard',
      actions: [
        FilledButton(
          onPressed: () => context.go('/admin/produk/baru'),
          child: const Text('TAMBAH PRODUK'),
        ),
      ],
      children: [
        products.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.section),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ErrorPanel(
            message: messageOf(error),
            onRetry: () => ref.invalidate(adminProductsProvider),
          ),
          data: (items) => items.isEmpty
              ? EmptyPanel(
                  title: 'Belum ada produk',
                  body:
                      'Tambahkan produk pertama supaya muncul di katalog toko.',
                  action: FilledButton(
                    onPressed: () => context.go('/admin/produk/baru'),
                    child: const Text('TAMBAH PRODUK'),
                  ),
                )
              : _DashboardContent(products: items),
        ),
      ],
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = products.where((p) => p.isActive).length;

    final perCollection = <String, int>{};
    for (final product in products) {
      perCollection.update(
        product.collection,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final collections = perCollection.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final latest = [...products]..sort((a, b) => b.id.compareTo(a.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            _StatTile(
              label: 'Total produk',
              value: products.length,
              hint: 'Semua yang tersimpan',
            ),
            _StatTile(
              label: 'Aktif',
              value: active,
              hint: 'Tampil di toko',
            ),
            _StatTile(
              label: 'Nonaktif',
              value: products.length - active,
              hint: 'Disembunyikan dari toko',
            ),
            _StatTile(
              label: 'Koleksi',
              value: collections.length,
              hint: 'Kelompok produk',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.section),
        Text('Produk per koleksi', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                for (final entry in collections)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text(
                            entry.key,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: entry.value / products.length,
                            minHeight: 8,
                            color: AppColors.ink,
                            backgroundColor: AppColors.surfaceRaised,
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '${entry.value}',
                            textAlign: TextAlign.end,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Produk terbaru', style: theme.textTheme.titleLarge),
            TextButton(
              onPressed: () => context.go('/admin/produk'),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Column(
            children: [
              for (final (index, product) in latest.take(5).indexed) ...[
                if (index > 0) const Divider(),
                InkWell(
                  onTap: () => context.go('/admin/produk/${product.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        ProductThumb(
                          path: product.images.isEmpty
                              ? null
                              : product.images.first,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge,
                              ),
                              Text(
                                '${product.collection}  •  ${formatRupiah(product.price)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StatusTag(active: product.isActive),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.hint,
  });

  final String label;
  final int value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 250,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Text('$value', style: theme.textTheme.displayMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(hint, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
