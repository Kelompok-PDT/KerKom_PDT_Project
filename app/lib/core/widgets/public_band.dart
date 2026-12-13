import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A full-width band with the page gutter, capped so wide screens stay readable.
class PublicBand extends StatelessWidget {
  const PublicBand({
    super.key,
    required this.child,
    this.sunken = false,
    this.background,
  });

  final Widget child;
  final bool sunken;

  /// Overrides the page surface. The footer is the only caller: it is an ink
  /// band, and it still wants the gutter and the cap above.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final gutter = MediaQuery.sizeOf(context).width >= 900
        ? AppSpacing.band
        : AppSpacing.xl;
    return ColoredBox(
      color:
          background ??
          (sunken
              ? context.palette.surfaceSunken
              : Theme.of(context).colorScheme.surface),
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
