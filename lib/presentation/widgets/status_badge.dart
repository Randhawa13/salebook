import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final Color? color;

  const StatusBadge({super.key, required this.status, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = color ?? _resolveColor(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.round),
      ),
      child: Text(
        status,
        style: theme.textTheme.labelSmall?.copyWith(
          color: badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _resolveColor(BuildContext context, String status) {
    final lower = status.toLowerCase();
    if (lower.contains('paid')) return AppColors.success;
    if (lower.contains('partial')) return AppColors.warning;
    if (lower.contains('unpaid') || lower.contains('overdue')) {
      return AppColors.danger;
    }
    if (lower.contains('quotation')) return AppColors.info;
    if (lower.contains('proforma')) return AppColors.accent;
    return Theme.of(context).colorScheme.outline;
  }
}
