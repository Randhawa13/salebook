import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../domain/providers/payment_provider.dart';
import '../../../generated/app_localizations.dart';

class PaymentStatusScreen extends ConsumerWidget {
  const PaymentStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final payment = ref.watch(paymentProvider);

    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          ref.read(paymentProvider.notifier).reset();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.paymentStatusTitle),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: _buildContent(context, ref, payment),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    PaymentFlowState payment,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    switch (payment.status) {
      case PaymentFlowStatus.verifying:
        return _StatusCard(
          icon: Icons.hourglass_top_rounded,
          iconColor: AppColors.info,
          title: l10n.verifyingPayment,
          subtitle: l10n.pleaseWait,
          showProgress: true,
        );
      case PaymentFlowStatus.success:
        return _StatusCard(
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.success,
          title: l10n.paymentSuccessful,
          subtitle: l10n.planActivated(payment.tier?.name ?? ''),
          primaryAction: _Action(
            label: l10n.done,
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        );
      case PaymentFlowStatus.failed:
        return _StatusCard(
          icon: Icons.error_rounded,
          iconColor: AppColors.danger,
          title: l10n.paymentFailed,
          subtitle: l10n.paymentFailedSubtitle,
          primaryAction: _Action(
            label: l10n.retry,
            onPressed: () => ref.read(paymentProvider.notifier).retryVerification(),
          ),
          secondaryAction: _Action(
            label: l10n.cancel,
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        );
      case PaymentFlowStatus.cancelled:
        return _StatusCard(
          icon: Icons.cancel_rounded,
          iconColor: AppColors.warning,
          title: l10n.paymentCancelled,
          subtitle: l10n.paymentCancelledSubtitle,
          primaryAction: _Action(
            label: l10n.tryAgain,
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        );
      case PaymentFlowStatus.pending:
        return _StatusCard(
          icon: Icons.schedule_rounded,
          iconColor: AppColors.info,
          title: l10n.paymentPending,
          subtitle: payment.errorMessage ?? l10n.paymentPendingSubtitle,
          primaryAction: _Action(
            label: l10n.retry,
            onPressed: () => ref.read(paymentProvider.notifier).retryVerification(),
          ),
          secondaryAction: _Action(
            label: l10n.cancel,
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        );
      case PaymentFlowStatus.error:
        return _StatusCard(
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.danger,
          title: l10n.somethingWentWrong,
          subtitle: payment.errorMessage ?? l10n.paymentErrorSubtitle,
          primaryAction: _Action(
            label: l10n.retry,
            onPressed: () => ref.read(paymentProvider.notifier).retryVerification(),
          ),
          secondaryAction: _Action(
            label: l10n.cancel,
            onPressed: () {
              ref.read(paymentProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        );
      default:
        return _StatusCard(
          icon: Icons.info_outline_rounded,
          iconColor: theme.colorScheme.onSurfaceVariant,
          title: l10n.paymentStatusTitle,
          subtitle: '',
        );
    }
  }
}

class _Action {
  final String label;
  final VoidCallback onPressed;

  _Action({required this.label, required this.onPressed});
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool showProgress;
  final _Action? primaryAction;
  final _Action? secondaryAction;

  const _StatusCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.showProgress = false,
    this.primaryAction,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showProgress)
            const CircularProgressIndicator()
          else
            Icon(icon, size: 72, color: iconColor),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
          if (primaryAction != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: primaryAction!.onPressed,
                child: Text(primaryAction!.label),
              ),
            ),
          ],
          if (secondaryAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: secondaryAction!.onPressed,
                child: Text(secondaryAction!.label),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
