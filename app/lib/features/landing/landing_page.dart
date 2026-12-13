import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/product.dart';
import '../../core/api/products_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/public_band.dart';
import '../../core/widgets/public_bar.dart';
import '../../core/widgets/public_footer.dart';

/// Landing: the swipeable hero banner, then the latest drop strip. There is no
/// brand/ABOUT copy here — that lives on `/about-us`.
///
/// The hero is the image at its own aspect ratio — never cropped — with one
/// call to action into the catalog overlaid at the bottom centre. Built with
/// this project's tokens: square corners, hairlines, no shadow, no newsletter
/// form (there is no list behind it, so the form would be a lie).
class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  /// The latest-drop strip, so the navbar's "Latest drop" can bring it into view
  /// instead of navigating to a second copy of the landing page.
  static final latestDropKey = GlobalKey();

  /// The footer, so the navbar's "Contact" can bring it into view.
  static final footerKey = GlobalKey();

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  /// The last hint (`section:tap`) that was scrolled for, so a rebuild or a
  /// resize does not yank the page back to that section.
  String? _handledHint;

  static const _banners = [
    'assets/lifestyle/IMG_5513.JPG.jpeg',
    'assets/lifestyle/IMG_5515.JPG.jpeg',
    'assets/lifestyle/IMG_5520.JPG.jpeg',
    'assets/lifestyle/IMG_5521.JPG.jpeg',
    'assets/lifestyle/IMG_5522.JPG.jpeg',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `GoRouter.maybeOf` looks the router up without depending on it, so the
    // same page would never rebuild for a query-only `go()`. Reading the state
    // here registers that dependency; the try keeps bare `MaterialApp` tests
    // (page pumped without a router) working.
    try {
      GoRouterState.of(context);
    } on GoError {
      // No GoRouter above this page.
    }
    _scrollToSectionIfAsked();
  }

  /// The navbar cannot call a method on this page, so it travels as
  /// `/?section=<name>&tap=N` and this is where the hint is honoured. The tap
  /// counter is what makes the second tap a new location to react to.
  void _scrollToSectionIfAsked() {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final uri = router.state.uri;
    if (uri.path != '/') return;
    final section = uri.queryParameters['section'];
    final target = switch (section) {
      latestDropSection => LandingPage.latestDropKey,
      contactSection => LandingPage.footerKey,
      _ => null,
    };
    if (target == null) return;
    final hint = '$section:${uri.queryParameters['tap'] ?? ''}';
    if (hint == _handledHint) return;
    _handledHint = hint;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = target.currentContext;
      if (!mounted || context == null) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows =
        ref.watch(productsProvider).value?.take(4).toList() ??
        const <Product>[];

    return Scaffold(
      appBar: const PublicBar(location: '/'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _HeroCarousel(images: _banners),
            _LatestDrop(rows: rows, key: LandingPage.latestDropKey),
            PublicFooter(key: LandingPage.footerKey),
          ],
        ),
      ),
    );
  }
}

/// Full-bleed banner carousel. The frame is the image's own 896×1200 ratio, so
/// the photo is never cropped at any width; the page scrolls to show the rest.
/// One button is overlaid at the bottom centre. Swipe, drag, or use the bars
/// underneath; it never auto-advances, so nothing moves while it is read.
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.images});

  final List<String> images;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  static const _bannerAspect = 896 / 1200;

  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _select(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
      return;
    }
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: _bannerAspect,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                      PointerDeviceKind.stylus,
                    },
                  ),
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: widget.images.length,
                    onPageChanged: (page) => setState(() => _index = page),
                    // `contain` on a frame matching the image: no crop even if
                    // a future banner ships a different ratio.
                    itemBuilder: (_, page) => Image.asset(
                      widget.images[page],
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: palette.surfaceSunken),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.xxl,
                child: Center(
                  child: FilledButton(
                    onPressed: () => context.go('/katalog'),
                    child: const Text('LIHAT KATALOG'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var page = 0; page < widget.images.length; page++)
                Semantics(
                  button: true,
                  selected: page == _index,
                  label: 'Banner ${page + 1} dari ${widget.images.length}',
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: InkWell(
                      onTap: () => _select(page),
                      child: Center(
                        child: Container(
                          width: 24,
                          height: 2,
                          color: page == _index
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

/// The "Latest Drop" strip under the banner: a sunken band with the heading,
/// a link to the catalog, and the newest products in the standard grid.
class _LatestDrop extends StatelessWidget {
  const _LatestDrop({super.key, required this.rows});

  final List<Product> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PublicBand(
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
