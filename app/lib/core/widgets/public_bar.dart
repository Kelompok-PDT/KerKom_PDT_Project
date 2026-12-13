import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Below this width the bar is one row: menu icon, centred wordmark.
///
/// 900 px is the edge the rest of the UI already breaks on, and it is the
/// narrowest width where six labels still fit on one row at a 48 px target.
const _wideBreakpoint = 900.0;

/// The fixed public header: a centred wordmark over the menu row.
///
/// Wide: one centred column, wordmark then links. Narrow: menu icon, centred
/// wordmark, and the same links in a full-screen black panel.
class PublicBar extends StatelessWidget implements PreferredSizeWidget {
  const PublicBar({super.key, required this.location});

  /// The router's current path, so the matching menu item reads as active.
  final String location;

  static const double height = 96;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    return AppBar(
      toolbarHeight: height,
      centerTitle: wide,
      titleSpacing: AppSpacing.lg,
      title: wide
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Wordmark(height: 30),
                _MenuRow(location: location),
              ],
            )
          : Row(
              children: [
                IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu),
                  onPressed: () => _openMenu(context),
                ),
                const Expanded(child: Center(child: _Wordmark(height: 44))),
                // Balances the leading icon so the wordmark sits dead centre.
                const SizedBox(width: 48),
              ],
            ),
    );
  }

  void _openMenu(BuildContext context) {
    showDialog<void>(
      context: context,
      // Black is the barrier, and the panel is ink on ink: the bar disappears.
      barrierColor: AppColors.ink,
      builder: (dialog) => Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final item in publicNavItems)
                        _PanelLink(
                          label: item.label,
                          active: item.isActive?.call(location) ?? false,
                          onTap: () {
                            Navigator.of(dialog).pop();
                            item.go(context);
                          },
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: IconButton(
                  tooltip: 'Tutup menu',
                  color: AppColors.surface,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(dialog).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mark itself, cut from `assets/logo/logo_final.svg` by
/// `tool/logo_wordmark.py`. Always a link home.
class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _go(context, '/'),
      child: SizedBox(
        height: 48,
        child: Center(
          child: Image.asset(
            'assets/logo/logo_wordmark.png',
            height: height,
            semanticLabel: 'Hello Monday',
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}

/// One 48 px row of 48 px targets, centred under the wordmark.
class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in publicNavItems)
            _NavLink(
              label: item.label,
              active: item.isActive?.call(location) ?? false,
              onTap: () => item.go(context),
            ),
        ],
      ),
    );
  }
}

/// Bold + underlined when active, plain otherwise. The decoration lives in the
/// button's text style so the row does not reflow when the page changes.
class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurface,
        minimumSize: const Size(48, 48),
        // The theme draws a 1 px box around every text button; the menu is bare.
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: _linkStyle(
          theme.textTheme.labelLarge!,
          active: active,
          underline: context.palette.orchid,
        ),
      ),
      child: Text(label),
    );
  }
}

/// A menu entry on the black panel: white, larger, same active rule.
class _PanelLink extends StatelessWidget {
  const _PanelLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.surface,
        minimumSize: const Size(48, 48),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        textStyle: _linkStyle(
          theme.textTheme.headlineMedium!,
          active: active,
          underline: theme.colorScheme.surface,
        ),
      ),
      child: Text(label),
    );
  }
}

/// Only weight and its underline change; the type scale stays the theme's.
TextStyle _linkStyle(
  TextStyle base, {
  required bool active,
  required Color underline,
}) {
  return base.copyWith(
    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
    decoration: active ? TextDecoration.underline : TextDecoration.none,
    decorationColor: underline,
    decorationThickness: 2,
  );
}

/// One entry in the public menu, its route, and whether it is the current page.
class PublicNavItem {
  const PublicNavItem(this.label, {required this.go, this.isActive});

  final String label;
  final void Function(BuildContext context) go;

  /// `null` for items that leave the page or open another app, so they are
  /// never underlined.
  final bool Function(String location)? isActive;
}

/// The spec's order: Home, Latest Drop, Collections, About Us, Contact, Policy.
///
/// Latest Drop and Contact are regions of `/`, so both are reached by a section
/// hint rather than a route — a second landing page would drift.
final List<PublicNavItem> publicNavItems = [
  PublicNavItem(
    'HOME',
    go: (context) => _go(context, '/'),
    isActive: (location) => location == '/',
  ),
  PublicNavItem(
    'LATEST DROP',
    go: (context) => _go(context, _sectionHint(latestDropSection)),
  ),
  PublicNavItem(
    'COLLECTIONS',
    go: (context) => _go(context, '/katalog'),
    isActive: (location) => location == '/katalog',
  ),
  PublicNavItem(
    'ABOUT US',
    go: (context) => _go(context, '/about-us'),
    isActive: (location) => location == '/about-us',
  ),
  PublicNavItem(
    'CONTACT',
    go: (context) => _go(context, _sectionHint(contactSection)),
  ),
  PublicNavItem(
    'POLICY',
    go: (context) => _go(context, '/policy'),
    isActive: (location) => location == '/policy',
  ),
  PublicNavItem(
    'ADMIN',
    go: (context) => _go(context, '/admin'),
    isActive: (location) => location == '/admin',
  ),
];

/// Section hints the landing listens for, so it can scroll that region in.
const latestDropSection = 'latest-drop';
const contactSection = 'contact';

/// The tap counter keeps a re-tap from being the same URI (go_router ignores an
/// identical location); the landing only reads `section`.
int _sectionTaps = 0;

String _sectionHint(String section) =>
    '/?section=$section&tap=${++_sectionTaps}';

/// Pushes a route when there is a router, so a page pumped without one still
/// renders its chrome.
void _go(BuildContext context, String location) {
  GoRouter.maybeOf(context)?.go(location);
}
