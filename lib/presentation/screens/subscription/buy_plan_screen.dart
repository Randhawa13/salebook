import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/country/country_registry.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/dashboard_options_provider.dart';
import '../../../domain/providers/payment_provider.dart';
import '../../../domain/providers/subscription_provider.dart';
import '../../../domain/services/payment_session.dart';
import '../../../generated/app_localizations.dart';
import 'payment_status_screen.dart';

class BuyPlanScreen extends ConsumerStatefulWidget {
  const BuyPlanScreen({super.key});

  @override
  ConsumerState<BuyPlanScreen> createState() => _BuyPlanScreenState();
}

class _BuyPlanScreenState extends ConsumerState<BuyPlanScreen> {
  SubscriptionDuration _duration = SubscriptionDuration.monthly;
  bool _durationInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_durationInitialized) {
      final subscription = ref.read(subscriptionProvider);
      if (subscription.isActive) {
        _duration = subscription.duration;
      }
      _durationInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final currencySymbol = countryConfig.currencySymbol;
    final scheme = theme.colorScheme;
    final payment = ref.watch(paymentProvider);
    final subscription = ref.watch(subscriptionProvider);

    ref.listen<PaymentFlowState>(paymentProvider, (previous, next) {
      _handlePaymentStateChange(previous, next);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.choosePlan),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CurrentPlanCard(subscription: subscription),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.selectDuration,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: SubscriptionDuration.values.map((duration) {
                  final selected = _duration == duration;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: duration == SubscriptionDuration.values.last
                            ? 0
                            : AppSpacing.sm,
                      ),
                      child: ChoiceChip(
                        label: Text(duration.label),
                        selected: selected,
                        onSelected: (_) => setState(() => _duration = duration),
                        selectedColor: scheme.primaryContainer,
                        backgroundColor: scheme.surfaceContainerLow,
                        labelStyle: TextStyle(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              l10n.chooseYourPlan,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _TrialPlanCard(
              onBuy: _buyTrial,
              isBusy: _isBusy(payment.status),
              trialUsed: subscription.trialUsed,
              currencySymbol: countryConfig.currencySymbol,
            ),
            const SizedBox(height: AppSpacing.md),
            _PlanCard(
              tier: SubscriptionTier.basic,
              duration: _duration,
              accent: AppColors.info,
              icon: Icons.star_border_rounded,
              currencySymbol: countryConfig.currencySymbol,
              features: [
                l10n.dashboard,
                l10n.invoices,
                l10n.products,
                l10n.customers,
                l10n.salesOverview,
                l10n.netProfit,
              ],
              onBuy: _buy,
              isBusy: _isBusy(payment.status),
              isCurrentPlan: subscription.isActive &&
                  subscription.tier == SubscriptionTier.basic,
            ),
            const SizedBox(height: AppSpacing.md),
            _PlanCard(
              tier: SubscriptionTier.standard,
              duration: _duration,
              accent: AppColors.secondary,
              icon: Icons.star_half_rounded,
              currencySymbol: countryConfig.currencySymbol,
              features: [
                l10n.everythingInBasic,
                l10n.purchases,
                l10n.expenses,
                l10n.gstReport,
                l10n.stockAdjustment,
                l10n.deliveryChallans,
                l10n.partyOutstanding,
                l10n.rateCard,
                l10n.itemProfit,
              ],
              onBuy: _buy,
              isBusy: _isBusy(payment.status),
              isCurrentPlan: subscription.isActive &&
                  subscription.tier == SubscriptionTier.standard,
            ),
            const SizedBox(height: AppSpacing.md),
            _PlanCard(
              tier: SubscriptionTier.premium,
              duration: _duration,
              accent: AppColors.warning,
              icon: Icons.star_rounded,
              currencySymbol: countryConfig.currencySymbol,
              features: [
                l10n.everythingInStandard,
                l10n.eWayBill,
                l10n.scanBill,
                l10n.balanceSheet,
                l10n.inventoryValuation,
                l10n.dailySales,
                l10n.monthlyProfit,
                l10n.bestProducts,
                l10n.stockMovement,
                l10n.gstExport,
                l10n.backupRestore,
                l10n.auditLog,
              ],
              onBuy: _buy,
              isBusy: _isBusy(payment.status),
              isCurrentPlan: subscription.isActive &&
                  subscription.tier == SubscriptionTier.premium,
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(SubscriptionTier tier) async {
    await ref.read(paymentProvider.notifier).startPayment(tier, _duration);
    if (mounted) {
      _showQrDialog();
    }
  }

  Future<void> _buyTrial() async {
    await ref.read(paymentProvider.notifier).startTrialPayment();
    if (mounted) {
      _showQrDialog();
    }
  }

  void _showQrDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _QrPaymentDialog(),
    );
  }

  void _handlePaymentStateChange(
    PaymentFlowState? previous,
    PaymentFlowState current,
  ) {
    if (current.status == PaymentFlowStatus.paymentPageReady) {
      return;
    }

    // The cancel button in the QR dialog already closes the dialog.
    // Stay on BuyPlanScreen so the user can retry immediately.
    if (current.status == PaymentFlowStatus.cancelled) {
      return;
    }

    if (current.status == PaymentFlowStatus.success) {
      _activateSubscription();
      if (Navigator.canPop(context)) Navigator.pop(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
      );
    } else if (current.status == PaymentFlowStatus.failed ||
        current.status == PaymentFlowStatus.pending ||
        current.status == PaymentFlowStatus.error) {
      // Close the QR dialog and show the status screen, but keep
      // BuyPlanScreen in the navigation stack so the user can go back
      // and retry without hitting a black screen.
      if (Navigator.canPop(context)) Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
      );
    }
  }

  bool _isBusy(PaymentFlowStatus status) {
    return status == PaymentFlowStatus.creating ||
        status == PaymentFlowStatus.verifying;
  }

  Future<void> _activateSubscription() async {
    final state = ref.read(paymentProvider);
    final tier = state.tier;
    if (tier == null) return;
    await ref.read(dashboardOptionsProvider.notifier).resetToTier(tier);
  }
}

class _CurrentPlanCard extends StatelessWidget {
  final SubscriptionState subscription;

  const _CurrentPlanCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: scheme.primaryContainer,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.currentPlan,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.isActive
                            ? '${subscription.tier.name} Plan'
                            : l10n.noActivePlan,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      if (subscription.isActive) ...[
                        if (subscription.startDate != null)
                          Text(
                            l10n.activeSince(_formatDate(subscription.startDate!)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                        if (subscription.expiryDate != null)
                          Text(
                            l10n.expiresOn(_formatDate(subscription.expiryDate!)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _QrPaymentDialog extends ConsumerStatefulWidget {
  const _QrPaymentDialog();

  @override
  ConsumerState<_QrPaymentDialog> createState() => _QrPaymentDialogState();
}

class _QrPaymentDialogState extends ConsumerState<_QrPaymentDialog> {
  Timer? _timer;
  Duration _remaining = PaymentSession.validDuration;

  @override
  void initState() {
    super.initState();
    _remaining = PaymentSession.instance.timeRemaining;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _remaining = PaymentSession.instance.timeRemaining;
      });
      if (_remaining == Duration.zero) {
        _timer?.cancel();
        ref.read(paymentProvider.notifier).cancelPayment();
        if (mounted) Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final payment = ref.watch(paymentProvider);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final currencySymbol = countryConfig.currencySymbol;

    final orderId = payment.walletRef;
    final upiQrData = payment.upiQrData;
    final upiUri = payment.upiUri;
    final amount = payment.amount;

    if (orderId == null || upiQrData == null || upiUri == null) {
      return const SizedBox.shrink();
    }

    final sessionValid = PaymentSession.instance.isActiveFor(orderId);
    final minutes = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');

    return PopScope<Object?>(
      canPop: false,
      child: Dialog(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.scanToPay,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Expires in $minutes:$seconds',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _remaining.inSeconds < 60
                        ? AppColors.danger
                        : AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: QrImageView(
                    data: upiQrData,
                    size: 220,
                    backgroundColor: Colors.white,
                    errorStateBuilder: (context, error) => const Icon(
                      Icons.qr_code_2_rounded,
                      size: 120,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Order: $orderId',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Amount: $currencySymbol${amount ?? subscriptionPrices[payment.tier!]![payment.duration!]!}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (!sessionValid) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Session expired. Please cancel and start a new payment.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: sessionValid
                        ? () => _checkStatus(context)
                        : null,
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(l10n.verifyPayment),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(paymentProvider.notifier).cancelPayment();
                      Navigator.pop(context);
                    },
                    child: Text(l10n.cancel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _checkStatus(BuildContext context) async {
    await ref.read(paymentProvider.notifier).checkPaymentStatus();
  }
}

class _TrialPlanCard extends StatelessWidget {
  final VoidCallback onBuy;
  final bool isBusy;
  final bool trialUsed;
  final String currencySymbol;

  const _TrialPlanCard({
    required this.onBuy,
    required this.isBusy,
    required this.trialUsed,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: scheme.surfaceContainerLowest,
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(Icons.workspace_premium_rounded, color: AppColors.success),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.trialPlan,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$currencySymbol${1.toStringAsFixed(0)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              trialUsed
                  ? l10n.trialAlreadyUsed
                  : l10n.trialPlanSubtitle(currencySymbol),
              style: theme.textTheme.bodySmall?.copyWith(
                color: trialUsed ? AppColors.danger : null,
              ),
            ),
            const Divider(height: AppSpacing.xxl),
            ...[
              l10n.everythingInStandard,
              l10n.eWayBill,
              l10n.scanBill,
              l10n.balanceSheet,
              l10n.inventoryValuation,
              l10n.dailySales,
              l10n.monthlyProfit,
              l10n.bestProducts,
              l10n.stockMovement,
              l10n.gstExport,
              l10n.backupRestore,
              l10n.auditLog,
            ].map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        feature,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (isBusy || trialUsed) ? null : onBuy,
                icon: const Icon(Icons.flash_on_rounded),
                label: isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(trialUsed ? l10n.trialUsed : l10n.startTrial),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final SubscriptionTier tier;
  final SubscriptionDuration duration;
  final Color accent;
  final IconData icon;
  final List<String> features;
  final Future<void> Function(SubscriptionTier tier) onBuy;
  final bool isBusy;
  final bool isCurrentPlan;
  final String currencySymbol;

  const _PlanCard({
    required this.tier,
    required this.duration,
    required this.accent,
    required this.icon,
    required this.features,
    required this.onBuy,
    required this.isBusy,
    required this.currencySymbol,
    this.isCurrentPlan = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final price = subscriptionPrices[tier]![duration]!;
    final perMonth = (price / duration.months).round();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: isCurrentPlan
            ? accent.withValues(alpha: 0.08)
            : scheme.surfaceContainerLowest,
        border: Border.all(
          color: isCurrentPlan
              ? accent.withValues(alpha: 1.0)
              : accent.withValues(alpha: 0.5),
          width: isCurrentPlan ? 2.5 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, color: accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            tier.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isCurrentPlan) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.2),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Text(
                                l10n.currentPlan,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '$currencySymbol$price',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.approxPerMonth('$currencySymbol$perMonth'),
              style: theme.textTheme.bodySmall,
            ),
            const Divider(height: AppSpacing.xxl),
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        feature,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isCurrentPlan || isBusy ? null : () => onBuy(tier),
                child: isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isCurrentPlan ? l10n.currentPlan : l10n.buyNow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
