import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../api/product.dart';
import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/format.dart';

/// The catalog grid from `ui-context.md`: three columns on a wide desktop, two
/// on a tablet, one on a phone, and no gutter — the 1px cell borders are the
/// separation. The ratio is 0.68 because the 56 px name bar sits under a 3:4
/// image: `w / (4w/3 + 56)`.
const productGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 480,
  childAspectRatio: 0.68,
);

/// One catalog tile: a 3:4 photo, then a 56 px bar carrying name and price.
///
/// The whole tile is one tap target that opens the product. On hover the photo
/// scales inside a clipped box — the layout never moves.
///
/// Every edge is drawn, so an empty cell in a partly-filled last row shows no
/// stray line: the card supplies top, right and bottom; [ProductGrid] supplies
/// only the left edge of the whole lattice.
class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = theme.colorScheme.outlineVariant;
    final product = widget.product;
    final image = product.images.isEmpty ? null : product.images.first;
    final animated = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Semantics(
      button: true,
      label: '${product.name}, ${formatRupiah(product.price)}',
      child: InkWell(
        onTap: () => context.go('/produk/${product.slug}'),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: line),
              right: BorderSide(color: line),
              bottom: BorderSide(color: line),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRect(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: AnimatedScale(
                      scale: _hovered && animated ? 1.02 : 1,
                      duration: Duration(milliseconds: animated ? 160 : 0),
                      child: image == null
                          ? Container(color: context.palette.surfaceRaised)
                          : CachedNetworkImage(
                              imageUrl: AppConfig.resolveUrl(image),
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Container(
                                color: context.palette.surfaceRaised,
                              ),
                              errorWidget: (_, _, _) => Container(
                                color: context.palette.surfaceRaised,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name.toUpperCase(),
                        style: theme.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      formatRupiah(product.price),
                      style: theme.textTheme.labelLarge?.copyWith(
                        // Prices sit in a column, so the digits must not wobble.
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The grid around [ProductCard]s. Only the left edge lives here; each card
/// draws its own top, right and bottom. That way a partly-filled last row draws
/// no line across its empty cells, and abutting cells still share one 1px line.
///
/// Always shrink-wrapped, because the frame must hug the last row — a
/// scrolling grid would stretch the left border down past the tiles.
/// `shortcut: builds every tile eagerly; revisit if the catalog passes ~200`.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.rows, this.padding = EdgeInsets.zero});

  final List<Product> rows;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant;
    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: line)),
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: productGridDelegate,
          itemCount: rows.length,
          itemBuilder: (_, index) => ProductCard(product: rows[index]),
        ),
      ),
    );
  }
}
