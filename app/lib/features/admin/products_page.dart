import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/admin_products_repository.dart';
import '../../core/api/api_error.dart';
import '../../core/api/product.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import 'admin_widgets.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, this.notice});

  /// A confirmation handed over by the form after a save.
  final String? notice;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  String _query = '';
  String? _notice;
  bool _noticeDanger = false;

  @override
  void initState() {
    super.initState();
    _notice = widget.notice;
  }

  void _announce(String message, {bool danger = false}) {
    if (!mounted) return;
    setState(() {
      _notice = message;
      _noticeDanger = danger;
    });
  }

  Future<void> _toggleActive(Product product, bool value) async {
    try {
      await ref
          .read(adminProductsRepositoryProvider)
          .setActive(product.id, isActive: value);
      ref.invalidate(adminProductsProvider);
      _announce(
        '${product.name} sekarang ${value ? 'aktif' : 'nonaktif'}.',
      );
    } on ApiException catch (error) {
      if (mounted) _announce(error.message, danger: true);
    }
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Hapus ${product.name}?'),
        content: const Text(
          'Produk hilang dari toko dan tidak bisa dikembalikan. '
          'Kalau hanya ingin menyembunyikan, matikan statusnya.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('BATAL'),
          ),
          DangerButton(
            label: 'HAPUS',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(adminProductsRepositoryProvider).delete(product.id);
      ref.invalidate(adminProductsProvider);
      _announce('${product.name} dihapus.');
    } on ApiException catch (error) {
      if (mounted) _announce(error.message, danger: true);
    }
  }

  bool _matches(Product product) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return product.name.toLowerCase().contains(q) ||
        product.slug.contains(q) ||
        product.collection.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(adminProductsProvider);

    return AdminScrollBody(
      title: 'Produk',
      actions: [
        FilledButton(
          onPressed: () => context.go('/admin/produk/baru'),
          child: const Text('TAMBAH PRODUK'),
        ),
      ],
      children: [
        if (_notice != null) ...[
          InlineNotice(message: _notice!, danger: _noticeDanger),
          const SizedBox(height: AppSpacing.lg),
        ],
        products.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => ErrorPanel(
            message: messageOf(error),
            onRetry: () => ref.invalidate(adminProductsProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyPanel(
                title: 'Belum ada produk',
                body: 'Tambahkan produk pertama supaya muncul di katalog toko.',
                action: OutlinedButton(
                  onPressed: () => context.go('/admin/produk/baru'),
                  child: const Text('TAMBAH PRODUK'),
                ),
              );
            }

            final visible = items.where(_matches).toList(growable: false);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_notice != null) ...[
                  InlineNotice(message: _notice!, danger: _noticeDanger),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AdminField(
                  label: 'Cari',
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Nama, slug, atau koleksi',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (visible.isEmpty)
                  EmptyPanel(
                    title: 'Tidak ada hasil',
                    body: 'Tidak ada produk yang cocok dengan "$_query".',
                  )
                else
                  for (final product in visible)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ProductRow(
                        product: product,
                        onEdit: () => context.go('/admin/produk/${product.id}'),
                        onDelete: () => _delete(product),
                        onToggle: (value) => _toggleActive(product, value),
                      ),
                    ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: product.isActive
              ? 'Aktif: tampil di toko'
              : 'Nonaktif: disembunyikan',
          child: Switch(value: product.isActive, onChanged: onToggle),
        ),
        IconButton(
          tooltip: 'Edit ${product.name}',
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
        ),
        IconButton(
          tooltip: 'Hapus ${product.name}',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ],
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${product.collection}  •  ${product.slug}',
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${formatRupiah(product.price)}  •  ${product.sizes.join(', ')}',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );

    final thumb = ProductThumb(
      path: product.images.isEmpty ? null : product.images.first,
    );

    return Card(
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 560;
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        thumb,
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: details),
                      ],
                    ),
                    Align(alignment: Alignment.centerRight, child: actions),
                  ],
                );
              }
              return Row(
                children: [
                  thumb,
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: details),
                  actions,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
