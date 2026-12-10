import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// The one shape every empty, error and not-found state uses: a short heading,
/// one sentence of plain text, and a single action.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.title,
    required this.body,
    required this.action,
    this.danger = false,
  });

  final String title;
  final String body;
  final Widget action;

  /// Paints the heading in the danger ink. For failures only.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: danger ? theme.colorScheme.error : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                body,
                // The spec sets empty states in bodyLarge and error copy one
                // step down, because a failure is not the page's subject.
                style: danger
                    ? theme.textTheme.bodyMedium
                    : theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.xl),
              action,
            ],
          ),
        ),
      ),
    );
  }
}
