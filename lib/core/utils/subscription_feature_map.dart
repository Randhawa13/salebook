import '../../domain/providers/subscription_provider.dart';

/// Maps dashboard option IDs to the subscription feature that unlocks them.
///
/// Options that are not listed here are considered basic/always available.
SubscriptionFeature? featureForDashboardOption(String optionId) {
  switch (optionId) {
    case 'summaryPurchases':
      return SubscriptionFeature.purchases;
    case 'summaryExpenses':
      return SubscriptionFeature.expenses;
    case 'quickPurchase':
      return SubscriptionFeature.purchases;
    case 'quickExpense':
      return SubscriptionFeature.expenses;
    case 'quickGstReport':
      return SubscriptionFeature.gstReport;
    case 'quickStockAdjustment':
      return SubscriptionFeature.stockAdjustment;
    case 'quickOutstanding':
      return SubscriptionFeature.partyOutstanding;
    case 'quickItemProfit':
      return SubscriptionFeature.itemProfit;
    case 'quickInventoryValuation':
      return SubscriptionFeature.inventoryValuation;
    case 'quickDeliveryChallan':
      return SubscriptionFeature.deliveryChallan;
    case 'quickRateCard':
      return SubscriptionFeature.rateCard;
    case 'quickBalanceSheet':
      return SubscriptionFeature.balanceSheet;
    case 'quickGstExport':
      return SubscriptionFeature.gstExport;
    case 'quickScanBill':
      return SubscriptionFeature.ocrScan;
    case 'quickDailySales':
      return SubscriptionFeature.dailySales;
    case 'quickMonthlyProfit':
      return SubscriptionFeature.monthlyProfit;
    case 'quickBestProducts':
      return SubscriptionFeature.bestProducts;
    case 'quickStockMovement':
      return SubscriptionFeature.stockMovement;
    case 'quickEwayBill':
      return SubscriptionFeature.ewayBill;
    default:
      return null;
  }
}

/// Returns the set of dashboard option IDs that should be enabled by default
/// for a given subscription tier.
Set<String> defaultEnabledOptionsForTier(SubscriptionTier tier) {
  final result = <String>{};
  for (final option in _tierFeaturesForDashboardOptions()) {
    if (option.feature == null || tier.index >= option.minTier.index) {
      result.add(option.id);
    }
  }
  return result;
}

class _TierMappedOption {
  final String id;
  final SubscriptionFeature? feature;
  final SubscriptionTier minTier;

  const _TierMappedOption(this.id, this.feature, this.minTier);
}

List<_TierMappedOption> _tierFeaturesForDashboardOptions() {
  const basic = SubscriptionTier.basic;
  const standard = SubscriptionTier.standard;
  const premium = SubscriptionTier.premium;

  return [
    // Basic options (always available)
    const _TierMappedOption('summarySales', null, basic),
    const _TierMappedOption('summaryReceivable', null, basic),
    const _TierMappedOption('netProfit', null, basic),
    const _TierMappedOption('salesOverview', null, basic),
    const _TierMappedOption('recentInvoices', null, basic),
    const _TierMappedOption('pendingPayments', null, basic),
    const _TierMappedOption('lowStock', null, basic),
    const _TierMappedOption('quickInvoice', null, basic),
    const _TierMappedOption('quickProduct', null, basic),
    const _TierMappedOption('quickCustomer', null, basic),

    // Standard features
    const _TierMappedOption('summaryPurchases', SubscriptionFeature.purchases, standard),
    const _TierMappedOption('summaryExpenses', SubscriptionFeature.expenses, standard),
    const _TierMappedOption('quickPurchase', SubscriptionFeature.purchases, standard),
    const _TierMappedOption('quickExpense', SubscriptionFeature.expenses, standard),
    const _TierMappedOption('quickGstReport', SubscriptionFeature.gstReport, standard),
    const _TierMappedOption('quickStockAdjustment', SubscriptionFeature.stockAdjustment, standard),
    const _TierMappedOption('quickOutstanding', SubscriptionFeature.partyOutstanding, standard),
    const _TierMappedOption('quickItemProfit', SubscriptionFeature.itemProfit, standard),
    const _TierMappedOption('quickDeliveryChallan', SubscriptionFeature.deliveryChallan, standard),
    const _TierMappedOption('quickRateCard', SubscriptionFeature.rateCard, standard),

    // Premium features
    const _TierMappedOption('quickInventoryValuation', SubscriptionFeature.inventoryValuation, premium),
    const _TierMappedOption('quickBalanceSheet', SubscriptionFeature.balanceSheet, premium),
    const _TierMappedOption('quickGstExport', SubscriptionFeature.gstExport, premium),
    const _TierMappedOption('quickScanBill', SubscriptionFeature.ocrScan, premium),
    const _TierMappedOption('quickDailySales', SubscriptionFeature.dailySales, premium),
    const _TierMappedOption('quickMonthlyProfit', SubscriptionFeature.monthlyProfit, premium),
    const _TierMappedOption('quickBestProducts', SubscriptionFeature.bestProducts, premium),
    const _TierMappedOption('quickStockMovement', SubscriptionFeature.stockMovement, premium),
    const _TierMappedOption('quickEwayBill', SubscriptionFeature.ewayBill, premium),
  ];
}
