import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/links.dart';

/// The public header: wordmark on the left, the two ways out on the right.
///
/// 56 px tall with a hairline underneath, so it reads as part of the page
/// rather than a floating bar. Below 700 px the two links collapse into one
/// menu button that opens a black panel — three labels do not fit on a phone.
/// [location] is the current route; the matching link is underlined in `orchid`.
class PublicBar extends StatelessWidget implements PreferredSizeWidget {
  const PublicBar({super.key, required this.location});

  final String location;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 700;

    return AppBar(
      titleSpacing: AppSpacing.lg,
      title: _BarLink(
        label: 'HELLO MONDAY',
        style: theme.textTheme.labelLarge,
        onTap: () => context.go('/'),
      ),
      actions: narrow
          ? [
              IconButton(
                onPressed: () => _openMenu(context),
                tooltip: 'Menu',
                icon: const Icon(Icons.menu, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
            ]
          : [
              _BarLink(
                label: 'KATALOG',
                style: theme.textTheme.labelMedium,
                active: location == '/katalog',
                onTap: () => context.go('/katalog'),
              ),
              _BarLink(
                label: 'WHATSAPP',
                style: theme.textTheme.labelMedium,
                onTap: () => openLink(context, whatsappUri()),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
    );
  }

  /// Full-screen black panel with the two links, per `ui-context.md`.
  void _openMenu(BuildContext context) {
    final router = GoRouter.of(context);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        void close() => Navigator.of(dialogContext).pop();
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: close,
                      tooltip: 'Tutup',
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  for (final (label, target) in const [
                    ('KATALOG', '/katalog'),
                    ('BERANDA', '/'),
                  ])
                    TextButton(
                      onPressed: () {
                        close();
                        router.go(target);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        alignment: Alignment.centerLeft,
                        textStyle: theme.textTheme.headlineMedium,
                      ),
                      child: Text(label),
                    ),
                  TextButton(
                    onPressed: () {
                      close();
                      openLink(context, whatsappUri());
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      alignment: Alignment.centerLeft,
                      textStyle: theme.textTheme.headlineMedium,
                    ),
                    child: const Text('WHATSAPP'),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BarLink extends StatelessWidget {
  const _BarLink({
    required this.label,
    required this.style,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final TextStyle? style;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        // `widthFactor: 1` keeps the link as wide as its label — without it the
        // title link expands across the bar and centres the wordmark.
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: active ? palette.orchid : Colors.transparent,
                ),
              ),
            ),
            child: Text(label, style: style),
          ),
        ),
      ),
    );
  }
}
