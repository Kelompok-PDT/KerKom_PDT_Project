import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_spacing.dart';

/// Frame around every logged-in admin page: sidebar on wide screens,
/// app bar + drawer on narrow ones.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const double _wideBreakpoint = 900;
  static const double _sidebarWidth = 240;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void logout() => ref.read(authControllerProvider.notifier).logout();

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
                onNavigate: (path) => context.go(path),
                onLogout: logout,
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('HELLO MONDAY ADMIN')),
      drawer: Drawer(
        child: SafeArea(
          child: Builder(
            builder: (drawerContext) => _AdminNav(
              location: location,
              onNavigate: (path) {
                // The shell outlives navigation, so the drawer must be closed by hand.
                Scaffold.of(drawerContext).closeDrawer();
                context.go(path);
              },
              onLogout: logout,
            ),
          ),
        ),
      ),
      body: child,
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

  bool _isSelected(String path) =>
      path == '/admin' ? location == '/admin' : location.startsWith(path);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HELLO MONDAY', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text('Admin toko', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
        _NavTile(
          label: 'DASHBOARD',
          icon: Icons.space_dashboard_outlined,
          selected: _isSelected('/admin'),
          onTap: () => onNavigate('/admin'),
        ),
        _NavTile(
          label: 'PRODUK',
          icon: Icons.checkroom_outlined,
          selected: _isSelected('/admin/produk'),
          onTap: () => onNavigate('/admin/produk'),
        ),
        const Spacer(),
        const Divider(),
        _NavTile(
          label: 'LIHAT TOKO',
          icon: Icons.storefront_outlined,
          selected: false,
          onTap: () => onNavigate('/'),
        ),
        _NavTile(
          label: 'KELUAR',
          icon: Icons.logout,
          selected: false,
          onTap: onLogout,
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
