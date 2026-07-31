import 'package:flutter/material.dart';
import '../../../core/constants/app_spacing.dart';

class LoadingOverlay extends StatelessWidget {
  final String? message;
  final bool isLoading;

  const LoadingOverlay({super.key, this.message, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      color: scheme.scrim.withValues(alpha: 0.32),
      child: Center(
        child: Card(
          elevation: 0,
          color: scheme.surfaceContainerLowest,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: scheme.primary,
                  strokeWidth: 3,
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(message!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
