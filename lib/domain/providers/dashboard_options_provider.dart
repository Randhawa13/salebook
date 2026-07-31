import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/subscription_feature_map.dart';
import 'subscription_provider.dart';

/// Provider that exposes the user's dashboard customization choices.
///
/// Basic options (e.g. sales, invoices, customers, products) are always
/// enabled and cannot be toggled. Additional modules can be enabled or
/// disabled by the user from Settings. Disabled modules are hidden from the
/// dashboard.
final dashboardOptionsProvider =
    StateNotifierProvider<DashboardOptionsNotifier, DashboardOptions>((ref) {
  return DashboardOptionsNotifier();
});

/// Identifiers for every dashboard module that can be shown or hidden.
///
/// Items marked as [isBasic] are considered core to the app and are always
/// enabled. The remaining items are optional and the user can toggle them.
class DashboardOption {
  final String id;
  final String label;
  final IconData icon;
  final bool isBasic;

  const DashboardOption({
    required this.id,
    required this.label,
    required this.icon,
    this.isBasic = false,
  });
}

/// The list of all known dashboard options, in display order.
///
/// The order here is used by the settings screen and by the dashboard when
/// building sections.
final List<DashboardOption> allDashboardOptions = [
  // Basic / always-enabled options
  const DashboardOption(
    id: 'summarySales',
    label: 'totalSales',
    icon: Icons.trending_up_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'summaryReceivable',
    label: 'receivable',
    icon: Icons.account_balance_wallet_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'netProfit',
    label: 'netProfit',
    icon: Icons.trending_up_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'salesOverview',
    label: 'salesOverview',
    icon: Icons.show_chart_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'recentInvoices',
    label: 'recentInvoices',
    icon: Icons.receipt_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'pendingPayments',
    label: 'partyOutstanding',
    icon: Icons.pending_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'lowStock',
    label: 'lowStock',
    icon: Icons.inventory_2_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'quickInvoice',
    label: 'newInvoice',
    icon: Icons.receipt_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'quickProduct',
    label: 'addProduct',
    icon: Icons.add_box_rounded,
    isBasic: true,
  ),
  const DashboardOption(
    id: 'quickCustomer',
    label: 'addCustomer',
    icon: Icons.person_add_rounded,
    isBasic: true,
  ),

  // Optional / toggleable options
  const DashboardOption(
    id: 'summaryPurchases',
    label: 'purchasesSummary',
    icon: Icons.shopping_cart_rounded,
  ),
  const DashboardOption(
    id: 'summaryExpenses',
    label: 'expensesSummary',
    icon: Icons.money_off_rounded,
  ),
  const DashboardOption(
    id: 'quickPurchase',
    label: 'purchases',
    icon: Icons.shopping_cart_rounded,
  ),
  const DashboardOption(
    id: 'quickExpense',
    label: 'expenses',
    icon: Icons.money_off_rounded,
  ),
  const DashboardOption(
    id: 'quickGstReport',
    label: 'gstReport',
    icon: Icons.account_balance_rounded,
  ),
  const DashboardOption(
    id: 'quickStockAdjustment',
    label: 'stockAdj',
    icon: Icons.tune_rounded,
  ),
  const DashboardOption(
    id: 'quickOutstanding',
    label: 'outstanding',
    icon: Icons.people_alt_rounded,
  ),
  const DashboardOption(
    id: 'quickItemProfit',
    label: 'itemProfit',
    icon: Icons.show_chart_rounded,
  ),
  const DashboardOption(
    id: 'quickInventoryValuation',
    label: 'inventoryVal',
    icon: Icons.assessment_rounded,
  ),
  const DashboardOption(
    id: 'quickDeliveryChallan',
    label: 'delivery',
    icon: Icons.local_shipping_rounded,
  ),
  const DashboardOption(
    id: 'quickRateCard',
    label: 'rateCardShort',
    icon: Icons.price_change_rounded,
  ),
  const DashboardOption(
    id: 'quickBalanceSheet',
    label: 'balanceSheet',
    icon: Icons.account_balance_rounded,
  ),
  const DashboardOption(
    id: 'quickGstExport',
    label: 'gstExportShort',
    icon: Icons.file_download_rounded,
  ),
  const DashboardOption(
    id: 'quickScanBill',
    label: 'scanBill',
    icon: Icons.document_scanner_rounded,
  ),
  const DashboardOption(
    id: 'quickDailySales',
    label: 'dailySalesShort',
    icon: Icons.show_chart_rounded,
  ),
  const DashboardOption(
    id: 'quickMonthlyProfit',
    label: 'monthlyProfitShort',
    icon: Icons.trending_up_rounded,
  ),
  const DashboardOption(
    id: 'quickBestProducts',
    label: 'bestProductsShort',
    icon: Icons.star_rounded,
  ),
  const DashboardOption(
    id: 'quickStockMovement',
    label: 'stockMove',
    icon: Icons.speed_rounded,
  ),
  const DashboardOption(
    id: 'quickEwayBill',
    label: 'eWayBill',
    icon: Icons.local_shipping_rounded,
  ),
];

/// Immutable state object representing the currently enabled dashboard options.
class DashboardOptions {
  final Set<String> enabledIds;

  const DashboardOptions({required this.enabledIds});

  /// All options that are marked as basic are always considered enabled.
  bool isEnabled(String id) {
    final option = allDashboardOptions.firstWhere(
      (o) => o.id == id,
      orElse: () => const DashboardOption(id: '', label: '', icon: Icons.help_rounded),
    );
    if (option.isBasic) return true;
    return enabledIds.contains(id);
  }

  /// Returns true when at least one non-basic option is currently disabled.
  bool get hasCustomizations =>
      allDashboardOptions.any((o) => !o.isBasic && !enabledIds.contains(o.id));

  DashboardOptions copyWith({Set<String>? enabledIds}) {
    return DashboardOptions(enabledIds: enabledIds ?? this.enabledIds);
  }
}

class DashboardOptionsNotifier extends StateNotifier<DashboardOptions> {
  static const _key = 'dashboard_enabled_options';

  DashboardOptionsNotifier()
      : super(
          DashboardOptions(
            enabledIds: _defaultEnabledIds,
          ),
        ) {
    _load();
  }

  /// By default every non-basic option is enabled so existing users keep the
  /// full dashboard experience until they explicitly disable something.
  static Set<String> get _defaultEnabledIds => allDashboardOptions
      .where((o) => !o.isBasic)
      .map((o) => o.id)
      .toSet();

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);
    if (stored != null) {
      state = DashboardOptions(enabledIds: stored.toSet());
    }
  }

  Future<void> _save(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.toList());
  }

  /// Toggle a non-basic option on or off.
  Future<void> setEnabled(String id, bool enabled) async {
    final option = allDashboardOptions.firstWhere(
      (o) => o.id == id,
      orElse: () => throw ArgumentError('Unknown dashboard option: $id'),
    );
    if (option.isBasic) return;

    final updated = Set<String>.from(state.enabledIds);
    if (enabled) {
      updated.add(id);
    } else {
      updated.remove(id);
    }
    state = state.copyWith(enabledIds: updated);
    await _save(updated);
  }

  Future<void> resetToDefaults() async {
    final defaults = _defaultEnabledIds;
    state = state.copyWith(enabledIds: defaults);
    await _save(defaults);
  }

  /// Resets dashboard options so all options available in the given tier are
  /// enabled. This is typically called after a subscription upgrade.
  Future<void> resetToTier(SubscriptionTier tier) async {
    final defaults = defaultEnabledOptionsForTier(tier);
    state = state.copyWith(enabledIds: defaults);
    await _save(defaults);
  }
}
