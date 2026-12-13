import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Frame around every logged-in admin page: a fixed sidebar on wide screens,
/// a top bar with a full-screen menu panel on narrow ones.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const double _wideBreakpoint = 900;
  static const double _sidebarWidth = 240;
  static const double _barHeight = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void logout() => ref.read(authControllerProvider.notifier).logout();
    void navigate(String path) => context.go(path);

    final wide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    if (wide) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: _sidebarWidth,
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: _AdminNav(
                location: location,
                onNavigate: navigate,
                onLogout: logout,
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _barHeight,
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu),
              onPressed: () => _openMenu(
                context,
                location: location,
                navigate: navigate,
                logout: logout,
              ),
            ),
            // Expanded + the matching spacer keeps the wordmark true centre.
            const Expanded(child: Center(child: _Brand(center: true))),
            const SizedBox(width: 48),
          ],
        ),
      ),
      body: child,
    );
  }

  /// The spec's full-screen black panel, the same mechanism as the public bar.
  void _openMenu(
    BuildContext context, {
    required String location,
    required ValueChanged<String> navigate,
    required VoidCallback logout,
  }) {
    showDialog<void>(
      context: context,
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
                      for (final item in adminNavItems)
                        _PanelLink(
                          label: item.label,
                          active: item.isActive(location),
                          onTap: () {
                            Navigator.of(dialog).pop();
                            item.selected(navigate, logout);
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

/// The mark, then the panel's name under it. The PNG, not the SVG: see the
/// pinned rendition in `feature-specs/3-admin-navbar-app.md`.
class _Brand extends StatelessWidget {
  const _Brand({this.center = false});

  final bool center;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/logo/logo_wordmark.png',
          height: 30,
          semanticLabel: 'Hello Monday',
          filterQuality: FilterQuality.medium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('ADMIN PANEL', style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _AdminNav extends StatelessWidget {
  const _AdminNav({
    required this.location,
    required this.onNavigate,
    required this.onLogout,
  });

  final String location;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: _Brand(),
        ),
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
        for (final item in adminNavItems.where((item) => item.bottom == false))
          _NavTile(
            label: item.label,
            icon: item.icon,
            selected: item.isActive(location),
            onTap: () => item.selected(onNavigate, onLogout),
          ),
        const Spacer(),
        const Divider(),
        for (final item in adminNavItems.where((item) => item.bottom))
          _NavTile(
            label: item.label,
            icon: item.icon,
            selected: false,
            onTap: () => item.selected(onNavigate, onLogout),
          ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: selected ? scheme.primary : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md + 2,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: AppSpacing.md),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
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
        textStyle: theme.textTheme.headlineMedium!.copyWith(
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          decoration: active ? TextDecoration.underline : TextDecoration.none,
          decorationColor: theme.colorScheme.surface,
          decorationThickness: 2,
        ),
      ),
      child: Text(label),
    );
  }
}

/// One entry in the admin menu: its label, icon, and what a tap does.
class AdminNavItem {
  const AdminNavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.selected,
    this.bottom = false,
  });

  final String label;
  final IconData icon;

  /// Whether the current location belongs to this item.
  final bool Function(String location) isActive;

  /// A route, or the action behind `LOG OUT`.
  final void Function(ValueChanged<String> navigate, VoidCallback logout)
  selected;

  /// The spec's last column: `VIEW STORE` and `LOG OUT` sit at the bottom.
  final bool bottom;
}

bool _under(String path, String location) =>
    path == '/admin' ? location == '/admin' : location.startsWith(path);

/// The spec's order: Dashboard, Product; then View Store, Log Out at the bottom.
final List<AdminNavItem> adminNavItems = [
  AdminNavItem(
    label: 'DASHBOARD',
    icon: Icons.space_dashboard_outlined,
    isActive: (location) => _under('/admin', location),
    selected: (navigate, _) => navigate('/admin'),
  ),
  AdminNavItem(
    label: 'PRODUCT',
    icon: Icons.checkroom_outlined,
    isActive: (location) => _under('/admin/produk', location),
    selected: (navigate, _) => navigate('/admin/produk'),
  ),
  AdminNavItem(
    label: 'VIEW STORE',
    icon: Icons.storefront_outlined,
    isActive: (_) => false,
    selected: (navigate, _) => navigate('/'),
    bottom: true,
  ),
  AdminNavItem(
    label: 'LOG OUT',
    icon: Icons.logout,
    isActive: (_) => false,
    selected: (_, logout) => logout(),
    bottom: true,
  ),
];
