import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Scrollable page body with a title row, centred and capped for wide screens.
/// Admin never uses display type: the page title tops out at `headlineMedium`.
class AdminScrollBody extends StatelessWidget {
  const AdminScrollBody({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.maxWidth = 960,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.md,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (actions.isNotEmpty)
                    Wrap(spacing: AppSpacing.sm, children: actions),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Failed load, with a way to try again.
class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Data tidak bisa dimuat',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: onRetry, child: const Text('COBA LAGI')),
        ],
      ),
    );
  }
}

/// Nothing here yet, and what to do about it.
class EmptyPanel extends StatelessWidget {
  const EmptyPanel({
    super.key,
    required this.title,
    required this.body,
    this.action,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(body, style: theme.textTheme.bodyLarge),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A label above the field, set in `labelMedium` uppercase. The theme has a
/// floating label as a fallback, but no admin form relies on it.
class AdminField extends StatelessWidget {
  const AdminField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

/// The result of a mutation, printed beside the thing it changed. A silent
/// success is indistinguishable from a silent failure, and a toast is not
/// allowed in this design.
class InlineNotice extends StatelessWidget {
  const InlineNotice({super.key, required this.message, this.danger = false});

  final String message;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: danger ? theme.colorScheme.error : context.palette.successInk,
      ),
    );
  }
}

/// Square product photo. Falls back to a plain block when there is none.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.path, this.size = 56});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placeholder = Container(
      width: size,
      height: size,
      color: palette.surfaceRaised,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: size / 3,
        color: palette.inkFaint,
      ),
    );
    final source = path;
    if (source == null) return placeholder;

    return SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImage(
        imageUrl: AppConfig.resolveUrl(source),
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(color: palette.surfaceSunken),
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}

/// Solid tag, no border: "Aktif" inverts, "Nonaktif" sinks into the page.
class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      color: active ? scheme.primary : context.palette.surfaceRaised,
      child: Text(
        active ? 'AKTIF' : 'NONAKTIF',
        style: theme.textTheme.labelMedium?.copyWith(
          color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Destructive action: hairline in danger ink, fills hazard on hover.
class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.error,
        side: BorderSide(color: scheme.error),
        shape: const RoundedRectangleBorder(),
      ).merge(
        ButtonStyle(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStateProperty.resolveWith((states) {
            return BorderSide(
              color: scheme.error,
              width: states.contains(WidgetState.focused) ? 2 : 1,
            );
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? context.palette.hazard
                : Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? scheme.onError
                : scheme.error;
          }),
        ),
      ),
      child: Text(label),
    );
  }
}
