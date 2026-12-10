import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/products_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/links.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/public_bar.dart';
import '../../core/widgets/status_message.dart';

/// The catalog: every active product in one dense grid.
///
/// No filter drawer, no sort dropdown, no quick-add — two products do not need
/// them, and there is no cart to add to.
class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      appBar: const PublicBar(location: '/katalog'),
      body: products.when(
        loading: () => const _SkeletonGrid(),
        error: (error, _) => StatusMessage(
          title: 'KATALOG GAGAL DIMUAT',
          body: '$error',
          danger: true,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(productsProvider),
            child: const Text('COBA LAGI'),
          ),
        ),
        data: (rows) => rows.isEmpty
            ? StatusMessage(
                title: 'BELUM ADA PRODUK',
                body: 'Drop berikutnya sedang disiapkan. Tanya admin kalau kamu '
                    'mau tahu kapan rilis.',
                action: OutlinedButton(
                  onPressed: () => openLink(context, whatsappUri()),
                  child: const Text('CHAT WHATSAPP'),
                ),
              )
            : SingleChildScrollView(
                child: ProductGrid(rows: rows, padding: _pagePadding(context)),
              ),
      ),
    );
  }
}

EdgeInsets _pagePadding(BuildContext context) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  return EdgeInsets.symmetric(
    horizontal: wide ? AppSpacing.xl : AppSpacing.lg,
    vertical: AppSpacing.section,
  );
}

/// Flat blocks on the final layout, so the page does not jump when data lands.
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    final raised = context.palette.surfaceRaised;
    return GridView.builder(
      padding: _pagePadding(context),
      gridDelegate: productGridDelegate,
      itemCount: 4,
      itemBuilder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ColoredBox(color: raised)),
          SizedBox(height: 56, child: ColoredBox(color: raised)),
        ],
      ),
    );
  }
}
