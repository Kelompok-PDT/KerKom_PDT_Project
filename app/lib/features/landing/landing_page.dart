import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/product.dart';
import '../../core/api/products_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/public_bar.dart';

/// Landing: the brand statement beside the hero photograph, then the latest
/// drop and the about copy.
///
/// The layout is ported from the source `HomePage` — headline and photo side by
/// side, a four-up product strip under it — rebuilt with this project's tokens:
/// square corners, hairlines, no shadow, no newsletter form (there is no list
/// behind it, so the form would be a lie).
class LandingPage extends ConsumerWidget {
  const LandingPage({super.key});

  static const _hero = 'assets/lifestyle/hero.jpeg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      appBar: const PublicBar(location: '/'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Hero(image: _hero),
            products.maybeWhen(
              data: (rows) => rows.isEmpty
                  ? const SizedBox.shrink()
                  : _LatestDrop(rows: rows.take(4).toList()),
              orElse: () => const SizedBox.shrink(),
            ),
            const _Brand(),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('CREATE A FASHION VIBE', style: theme.textTheme.displayMedium),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Kaos hitam untuk anak gen-z yang sehari-hari pakai kaos buat '
            'kuliah.',
            style: theme.textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: () => context.go('/katalog'),
          child: const Text('LIHAT KATALOG'),
        ),
      ],
    );

    final photo = AspectRatio(
      aspectRatio: 3 / 4,
      child: Image.asset(
        image,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) =>
            ColoredBox(color: context.palette.surfaceSunken),
      ),
    );

    return _Band(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 3, child: copy),
                const SizedBox(width: AppSpacing.band),
                Expanded(flex: 2, child: photo),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                photo,
                const SizedBox(height: AppSpacing.xxl),
                copy,
              ],
            ),
    );
  }
}

class _LatestDrop extends StatelessWidget {
  const _LatestDrop({required this.rows});

  final List<Product> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Band(
      sunken: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'LATEST DROP',
                  style: theme.textTheme.headlineLarge,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/katalog'),
                child: const Text('SEMUA PRODUK'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          ProductGrid(rows: rows),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Band(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ABOUT', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Text(
              'Product Hello Monday adalah sebuah brand baju yang dibuat dan '
              'dibangun untuk anak-anak gen-z yang sehari-hari senang '
              'menggunakan baju kaos untuk kuliah.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gutter = MediaQuery.sizeOf(context).width >= 900
        ? AppSpacing.band
        : AppSpacing.xl;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: gutter,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Text('© 2026 HELLO MONDAY', style: theme.textTheme.labelMedium),
    );
  }
}

/// A full-width band with the page gutter, capped so wide screens stay readable.
class _Band extends StatelessWidget {
  const _Band({required this.child, this.sunken = false});

  final Widget child;
  final bool sunken;

  @override
  Widget build(BuildContext context) {
    final gutter = MediaQuery.sizeOf(context).width >= 900
        ? AppSpacing.band
        : AppSpacing.xl;
    return ColoredBox(
      color: sunken
          ? context.palette.surfaceSunken
          : Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: gutter,
          vertical: AppSpacing.section,
        ),
        // `width: double.infinity` inside the cap: without it `Center` gives the
        // child loose constraints, so a Column shrinks to its widest line and
        // centres instead of starting on the gutter.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}
