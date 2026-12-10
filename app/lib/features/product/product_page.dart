import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/product.dart';
import '../../core/api/products_repository.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import '../../core/utils/links.dart';
import '../../core/widgets/public_bar.dart';
import '../../core/widgets/status_message.dart';

/// Product detail: gallery on the left, buy box on the right.
///
/// There is no cart, so the only primary action is the WhatsApp handoff. The
/// chosen size rides along in the pre-filled message.
class ProductPage extends ConsumerStatefulWidget {
  const ProductPage({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends ConsumerState<ProductPage> {
  int _image = 0;
  String? _size;

  @override
  void didUpdateWidget(ProductPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The router reuses this State when only the slug changes.
    if (oldWidget.slug != widget.slug) {
      _image = 0;
      _size = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productBySlugProvider(widget.slug));

    return Scaffold(
      appBar: PublicBar(location: '/produk/${widget.slug}'),
      body: product.when(
        loading: () => const _SkeletonDetail(),
        error: (error, _) => StatusMessage(
          title: 'PRODUK GAGAL DIMUAT',
          body: '$error',
          danger: true,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(productsProvider),
            child: const Text('COBA LAGI'),
          ),
        ),
        data: (row) => row == null
            ? StatusMessage(
                title: 'PRODUK TIDAK DITEMUKAN',
                body: 'Produk ini sudah tidak ada atau sudah tidak dijual.',
                action: OutlinedButton(
                  onPressed: () => context.go('/katalog'),
                  child: const Text('LIHAT KATALOG'),
                ),
              )
            : _Detail(
                product: row,
                image: _image,
                size: _size,
                onPickImage: (index) => setState(() => _image = index),
                onPickSize: (size) => setState(() => _size = size),
              ),
      ),
    );
  }
}

/// The detail layout as flat blocks, so nothing shifts when the row arrives.
class _SkeletonDetail extends StatelessWidget {
  const _SkeletonDetail();

  @override
  Widget build(BuildContext context) {
    final raised = context.palette.surfaceRaised;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final gallery = AspectRatio(
          aspectRatio: 3 / 4,
          child: ColoredBox(color: raised),
        );
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? AppSpacing.band : AppSpacing.xl,
            vertical: AppSpacing.section,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: gallery),
                        const SizedBox(width: AppSpacing.band),
                        const Spacer(flex: 2),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [gallery, const SizedBox(height: AppSpacing.xxl)],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.product,
    required this.image,
    required this.size,
    required this.onPickImage,
    required this.onPickSize,
  });

  final Product product;
  final int image;
  final String? size;
  final ValueChanged<int> onPickImage;
  final ValueChanged<String> onPickSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final gallery = _Gallery(
          product: product,
          index: image,
          onPick: onPickImage,
        );
        final buyBox = _BuyBox(product: product, size: size, onPick: onPickSize);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? AppSpacing.band : AppSpacing.xl,
            vertical: AppSpacing.section,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: gallery),
                        const SizedBox(width: AppSpacing.band),
                        Expanded(flex: 2, child: buyBox),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        gallery,
                        const SizedBox(height: AppSpacing.xxl),
                        buyBox,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.product,
    required this.index,
    required this.onPick,
  });

  final Product product;
  final int index;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant;
    final images = product.images;
    final current = images.isEmpty ? null : images[index.clamp(0, images.length - 1)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border.all(color: line)),
            child: current == null
                ? ColoredBox(color: context.palette.surfaceRaised)
                : CachedNetworkImage(
                    imageUrl: AppConfig.resolveUrl(current),
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        ColoredBox(color: context.palette.surfaceRaised),
                    errorWidget: (_, _, _) =>
                        ColoredBox(color: context.palette.surfaceRaised),
                  ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < images.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                _Thumb(
                  path: images[i],
                  selected: i == index,
                  onTap: () => onPick(i),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.path,
    required this.selected,
    required this.onTap,
  });

  final String path;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? scheme.outline : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: CachedNetworkImage(
          imageUrl: AppConfig.resolveUrl(path),
          fit: BoxFit.cover,
          placeholder: (_, _) => ColoredBox(color: context.palette.surfaceRaised),
          errorWidget: (_, _, _) =>
              ColoredBox(color: context.palette.surfaceRaised),
        ),
      ),
    );
  }
}

class _BuyBox extends StatelessWidget {
  const _BuyBox({
    required this.product,
    required this.size,
    required this.onPick,
  });

  final Product product;
  final String? size;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shopee = product.shopeeUrl;
    final tokopedia = product.tokopediaUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(product.name.toUpperCase(), style: theme.textTheme.displayMedium),
        const SizedBox(height: AppSpacing.md),
        Text(formatRupiah(product.price), style: theme.textTheme.headlineLarge),
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(product.description, style: theme.textTheme.bodyLarge),
        ],
        if (product.sizes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          Text('UKURAN', style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < product.sizes.length; i++)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          right: i == product.sizes.length - 1
                              ? BorderSide.none
                              : BorderSide(color: theme.colorScheme.outlineVariant),
                        ),
                      ),
                      child: _SizeCell(
                        label: product.sizes[i],
                        selected: product.sizes[i] == size,
                        onTap: () => onPick(product.sizes[i]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        FilledButton(
          onPressed: () => openLink(
            context,
            whatsappUri(productName: product.name, size: size),
          ),
          child: const Text('CHAT WHATSAPP'),
        ),
        if (shopee != null || tokopedia != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (shopee != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => openLink(context, Uri.parse(shopee)),
                    child: const Text('SHOPEE'),
                  ),
                ),
              if (shopee != null && tokopedia != null)
                const SizedBox(width: AppSpacing.sm),
              if (tokopedia != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => openLink(context, Uri.parse(tokopedia)),
                    child: const Text('TOKOPEDIA'),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One square cell of the size strip. Selected inverts to ink.
class _SizeCell extends StatelessWidget {
  const _SizeCell({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        color: selected ? scheme.primary : scheme.surface,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
