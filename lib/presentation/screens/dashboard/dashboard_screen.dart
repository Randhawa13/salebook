import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/invoice_model.dart';
import '../../../data/models/product_model.dart';
import '../../../core/utils/subscription_feature_map.dart';
import '../../../domain/providers/dashboard_options_provider.dart';
import '../../../domain/providers/dashboard_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/subscription_provider.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../generated/app_localizations.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../challans/delivery_challan_list_screen.dart';
import '../customers/add_customer_screen.dart';
import '../customers/customer_list_screen.dart';
import '../expenses/expense_list_screen.dart';
import '../inventory/stock_adjustment_screen.dart';
import '../invoices/create_invoice_screen.dart';
import '../invoices/eway_bill_screen.dart';
import '../invoices/invoice_detail_screen.dart';
import '../invoices/invoice_list_screen.dart';
import '../ocr/ocr_scan_screen.dart';
import '../products/add_product_screen.dart';
import '../products/product_list_screen.dart';
import '../purchases/purchase_list_screen.dart';
import '../reports/balance_sheet_screen.dart';
import '../reports/best_products_screen.dart';
import '../reports/daily_sales_screen.dart';
import '../reports/gst_export_screen.dart';
import '../reports/gst_summary_screen.dart';
import '../reports/inventory_valuation_screen.dart';
import '../reports/item_profit_screen.dart';
import '../reports/monthly_profit_screen.dart';
import '../reports/party_outstanding_screen.dart';
import '../reports/rate_card_screen.dart';
import '../reports/stock_movement_screen.dart';
import '../settings/settings_screen.dart';
import '../../../routes/app_router.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  DateTime? _lastBackPressTime;
  late final AnimationController _animationController;

  final List<Widget> _screens = const [
    _HomeTab(),
    InvoiceListScreen(),
    ProductListScreen(),
    CustomerListScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return false;
    }

    final now = DateTime.now();
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.pressBackAgainToExit),
          duration: const Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _screens[_currentIndex],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_outlined),
              selectedIcon: const Icon(Icons.receipt),
              label: l10n.invoices,
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2),
              label: l10n.products,
            ),
            NavigationDestination(
              icon: const Icon(Icons.people_outline),
              selectedIcon: const Icon(Icons.people),
              label: l10n.customers,
            ),
          ],
        ),
        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.invoiceShort),
              )
            : null,
      ),
    );
  }
}

class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab();

  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final stats = ref.watch(dashboardProvider);
    final invoices = ref.watch(invoiceProvider);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final lowStockProducts = ref.watch(lowStockProductsProvider);
    final options = ref.watch(dashboardOptionsProvider);
    final subscription = ref.watch(subscriptionProvider);

    final recentInvoices = invoices.take(5).toList();
    final pendingInvoices = invoices
        .where((i) => i.paymentStatus != 'Paid')
        .take(5)
        .toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dashboard,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.welcomeBack,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    ),
                    icon: Icon(
                      Icons.settings_rounded,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Subscription plan banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: _SubscriptionBanner(),
            ),
          ),

          // Animated summary cards
          SliverToBoxAdapter(
            child: SizedBox(
              height: 150,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                children: [
                  if (_optionAvailable(options, subscription, 'summarySales')) ...[
                    _AnimatedSummaryCard(
                      animation: _controller,
                      index: 0,
                      title: l10n.totalSales,
                      value: stats.totalSales,
                      countryCode: company?.countryCode,
                      subtitle: '${CurrencyFormatter.formatCompact(stats.totalCollected, countryCode: company?.countryCode)} ${l10n.collected}',
                      icon: Icons.trending_up_rounded,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (_optionAvailable(options, subscription, 'summaryReceivable')) ...[
                    _AnimatedSummaryCard(
                      animation: _controller,
                      index: 1,
                      title: l10n.receivable,
                      countryCode: company?.countryCode,
                      value: stats.totalReceivable,
                      subtitle: '${stats.unpaidCount} ${l10n.unpaid}',
                      icon: Icons.account_balance_wallet_rounded,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (_optionAvailable(options, subscription, 'summaryPurchases')) ...[
                    _AnimatedSummaryCard(
                      animation: _controller,
                      index: 2,
                      title: l10n.purchases,
                      countryCode: company?.countryCode,
                      value: stats.totalPurchases,
                      subtitle: l10n.stockBought,
                      icon: Icons.shopping_cart_rounded,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (_optionAvailable(options, subscription, 'summaryExpenses')) ...[
                    _AnimatedSummaryCard(
                      animation: _controller,
                      index: 3,
                      title: l10n.expenses,
                      countryCode: company?.countryCode,
                      value: stats.totalExpenses,
                      subtitle: l10n.overheads,
                      icon: Icons.money_off_rounded,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ),

          // Net profit card
          if (_optionAvailable(options, subscription, 'netProfit'))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: _NetProfitCard(stats: stats),
              ),
            ),

          // Sales overview chart
          if (_optionAvailable(options, subscription, 'salesOverview')) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: SectionHeader(
                  title: l10n.salesOverview,
                  trailing: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DailySalesScreen(),
                      ),
                    ),
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _SalesOverviewChart(
                  invoices: invoices,
                  currencySymbol: countryConfig.currencySymbol,
                ),
              ),
            ),
          ],

          // Quick actions
          if (_optionAvailable(options, subscription, 'quickInvoice') ||
              _optionAvailable(options, subscription, 'quickProduct') ||
              _optionAvailable(options, subscription, 'quickCustomer') ||
              _optionAvailable(options, subscription, 'quickPurchase') ||
              _optionAvailable(options, subscription, 'quickExpense') ||
              _optionAvailable(options, subscription, 'quickGstReport') ||
              _optionAvailable(options, subscription, 'quickStockAdjustment') ||
              _optionAvailable(options, subscription, 'quickOutstanding') ||
              _optionAvailable(options, subscription, 'quickItemProfit') ||
              _optionAvailable(options, subscription, 'quickInventoryValuation') ||
              _optionAvailable(options, subscription, 'quickDeliveryChallan') ||
              _optionAvailable(options, subscription, 'quickRateCard') ||
              _optionAvailable(options, subscription, 'quickBalanceSheet') ||
              _optionAvailable(options, subscription, 'quickGstExport') ||
              _optionAvailable(options, subscription, 'quickScanBill') ||
              _optionAvailable(options, subscription, 'quickDailySales') ||
              _optionAvailable(options, subscription, 'quickMonthlyProfit') ||
              _optionAvailable(options, subscription, 'quickBestProducts') ||
              _optionAvailable(options, subscription, 'quickStockMovement') ||
              _optionAvailable(options, subscription, 'quickEwayBill')) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: SectionHeader(title: l10n.quickActions),
              ),
            ),
            const SliverToBoxAdapter(
              child: _QuickActionsPanel(),
            ),
          ],

          // Low stock products
          if (_optionAvailable(options, subscription, 'lowStock')) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: SectionHeader(
                  title: '${l10n.stock} • ${l10n.lowStock} (${lowStockProducts.length})',
                  trailing: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductListScreen(),
                      ),
                    ),
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _LowStockList(products: lowStockProducts.take(10).toList()),
            ),
          ],

          // Pending payments
          if (_optionAvailable(options, subscription, 'pendingPayments')) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: SectionHeader(
                  title: 'Pending Payments (${pendingInvoices.length})',
                  trailing: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PartyOutstandingScreen(),
                      ),
                    ),
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _PendingPaymentsList(invoices: pendingInvoices),
            ),
          ],

          // Recent invoices
          if (_optionAvailable(options, subscription, 'recentInvoices')) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: SectionHeader(
                  title: l10n.recentInvoices,
                  trailing: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InvoiceListScreen(),
                      ),
                    ),
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),
            ),
            if (recentInvoices.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxxl),
                  child: EmptyStateWidget(
                    icon: Icons.receipt_rounded,
                    title: l10n.noInvoices,
                    subtitle: l10n.createFirstInvoice,
                    actionLabel: l10n.newInvoice,
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateInvoiceScreen(),
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList.separated(
                  itemCount: recentInvoices.length,
                  separatorBuilder: (context, index) => const SizedBox(
                    height: AppSpacing.sm,
                  ),
                  itemBuilder: (context, index) {
                    final invoice = recentInvoices[index];
                    return _InvoiceListTile(invoice: invoice);
                  },
                ),
              ),
          ],
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxl),
          ),
        ],
      ),
    );
  }

  bool _optionAvailable(
    DashboardOptions options,
    SubscriptionState subscription,
    String optionId,
  ) {
    if (!options.isEnabled(optionId)) return false;
    final feature = featureForDashboardOption(optionId);
    if (feature == null) return true;
    return subscription.isFeatureAvailable(feature);
  }
}

class _SubscriptionBanner extends ConsumerWidget {
  const _SubscriptionBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final subscription = ref.watch(subscriptionProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (subscription.isPremium && subscription.isActive) {
      return const SizedBox.shrink();
    }

    final isBasic = subscription.tier == SubscriptionTier.basic;
    final title = isBasic ? l10n.unlockAllFeatures : l10n.upgradePlan;
    final subtitle = isBasic
        ? l10n.basicPlanLimitedFeatures
        : l10n.upgradeToPremiumForAllFeatures;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: scheme.tertiaryContainer,
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRouter.buyPlan),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: scheme.onTertiaryContainer,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onTertiaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: scheme.onTertiaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSummaryCard extends StatelessWidget {
  final AnimationController animation;
  final int index;
  final String title;
  final double value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String? countryCode;

  const _AnimatedSummaryCard({
    required this.animation,
    required this.index,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.countryCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animation,
        curve: Interval(
          index * 0.1,
          0.6 + index * 0.1,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    final fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animation,
        curve: Interval(
          index * 0.1,
          0.5 + index * 0.1,
          curve: Curves.easeOut,
        ),
      ),
    );

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: SizedBox(
          width: 160,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              color: scheme.surfaceContainerLowest,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _AnimatedNumber(
                    value: value,
                    builder: (animatedValue) => Text(
                      CurrencyFormatter.formatCompact(
                        animatedValue,
                        countryCode: countryCode,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.textTheme.labelSmall?.color?.withValues(alpha: 0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedNumber extends StatefulWidget {
  final double value;
  final Widget Function(double) builder;

  const _AnimatedNumber({required this.value, required this.builder});

  @override
  State<_AnimatedNumber> createState() => _AnimatedNumberState();
}

class _AnimatedNumberState extends State<_AnimatedNumber>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _AnimatedNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(begin: oldWidget.value, end: widget.value)
          .animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => widget.builder(_animation.value),
    );
  }
}

class _NetProfitCard extends StatelessWidget {
  final DashboardStats stats;

  const _NetProfitCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isProfit = stats.netProfit >= 0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: isProfit ? scheme.secondaryContainer : scheme.errorContainer,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (isProfit ? scheme.onSecondaryContainer : scheme.onErrorContainer)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                isProfit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: isProfit
                    ? scheme.onSecondaryContainer
                    : scheme.onErrorContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.netProfit,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isProfit
                          ? scheme.onSecondaryContainer
                          : scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _AnimatedNumber(
                    value: stats.netProfit,
                    builder: (animatedValue) => Text(
                      CurrencyFormatter.format(animatedValue),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isProfit
                            ? scheme.onSecondaryContainer
                            : scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SalesOverviewChart extends StatelessWidget {
  final List<InvoiceModel> invoices;
  final String currencySymbol;

  const _SalesOverviewChart({
    required this.invoices,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();

    final dailySales = <DateTime, double>{};
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailySales[date] = 0;
    }

    for (final inv in invoices) {
      final date = DateTime(inv.date.year, inv.date.month, inv.date.day);
      if (dailySales.containsKey(date)) {
        dailySales[date] = dailySales[date]! + inv.totalAmount;
      }
    }

    final sortedDates = dailySales.keys.toList()..sort();
    final spots = sortedDates.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), dailySales[e.value] ?? 0);
    }).toList();

    final maxY = dailySales.values.isEmpty
        ? 1000.0
        : (dailySales.values.reduce((a, b) => a > b ? a : b) * 1.2)
            .toDouble();

    if (spots.isEmpty || maxY <= 0) {
      return SizedBox(
        height: 180,
        child: Card(
          child: Center(
            child: Text(
              l10n.noSalesData,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: scheme.surfaceContainerLowest,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
        child: AspectRatio(
          aspectRatio: 1.8,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: scheme.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < sortedDates.length) {
                        final date = sortedDates[index];
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${date.day}',
                            style: theme.textTheme.labelSmall,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '$currencySymbol${(value / 1000).toStringAsFixed(0)}k',
                        style: theme.textTheme.labelSmall,
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: scheme.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: scheme.primary.withValues(alpha: 0.12),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => scheme.inverseSurface,
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final index = spot.x.toInt();
                      if (index >= 0 && index < sortedDates.length) {
                        final date = sortedDates[index];
                        return LineTooltipItem(
                          '${date.day}/${date.month}\n${CurrencyFormatter.format(spot.y)}',
                          TextStyle(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }
                      return null;
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionsPanel extends ConsumerWidget {
  const _QuickActionsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final options = ref.watch(dashboardOptionsProvider);
    final subscription = ref.watch(subscriptionProvider);

    final actions = [
      _QuickActionItem(
        optionId: 'quickInvoice',
        icon: Icons.receipt_rounded,
        label: l10n.newInvoice,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickProduct',
        icon: Icons.add_box_rounded,
        label: l10n.addProduct,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProductScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickCustomer',
        icon: Icons.person_add_rounded,
        label: l10n.addCustomer,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickPurchase',
        icon: Icons.shopping_cart_rounded,
        label: l10n.purchases,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PurchaseListScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickExpense',
        icon: Icons.money_off_rounded,
        label: l10n.expenses,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickGstReport',
        icon: Icons.account_balance_rounded,
        label: l10n.gstReport,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GstSummaryScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickStockAdjustment',
        icon: Icons.tune_rounded,
        label: l10n.stockAdj,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StockAdjustmentScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickOutstanding',
        icon: Icons.people_alt_rounded,
        label: l10n.outstanding,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PartyOutstandingScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickItemProfit',
        icon: Icons.show_chart_rounded,
        label: l10n.itemProfit,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ItemProfitReportScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickInventoryValuation',
        icon: Icons.assessment_rounded,
        label: l10n.inventoryVal,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const InventoryValuationScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickDeliveryChallan',
        icon: Icons.local_shipping_rounded,
        label: l10n.delivery,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DeliveryChallanListScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickRateCard',
        icon: Icons.price_change_rounded,
        label: l10n.rateCardShort,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RateCardScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickBalanceSheet',
        icon: Icons.account_balance_rounded,
        label: l10n.balanceSheet,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BalanceSheetScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickGstExport',
        icon: Icons.file_download_rounded,
        label: l10n.gstExportShort,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GstExportScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickScanBill',
        icon: Icons.document_scanner_rounded,
        label: l10n.scanBill,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OcrScanScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickDailySales',
        icon: Icons.show_chart_rounded,
        label: l10n.dailySalesShort,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DailySalesScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickMonthlyProfit',
        icon: Icons.trending_up_rounded,
        label: l10n.monthlyProfitShort,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MonthlyProfitScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickBestProducts',
        icon: Icons.star_rounded,
        label: l10n.bestProductsShort,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BestProductsScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickStockMovement',
        icon: Icons.speed_rounded,
        label: l10n.stockMove,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StockMovementScreen()),
        ),
      ),
      _QuickActionItem(
        optionId: 'quickEwayBill',
        icon: Icons.local_shipping_rounded,
        label: l10n.eWayBill,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EwayBillScreen()),
        ),
      ),
    ];

    final visibleActions = actions
        .where((a) {
          if (!options.isEnabled(a.optionId)) return false;
          final feature = featureForDashboardOption(a.optionId);
          if (feature == null) return true;
          return subscription.isFeatureAvailable(feature);
        })
        .toList();

    if (visibleActions.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: (visibleActions.length / 2).ceil(),
        separatorBuilder: (context, index) => const SizedBox(
          width: AppSpacing.md,
        ),
        itemBuilder: (context, columnIndex) {
          final firstIndex = columnIndex * 2;
          final secondIndex = firstIndex + 1;
          return SizedBox(
            width: 88,
            child: Column(
              children: [
                Expanded(
                  child: _QuickActionChip(
                    icon: visibleActions[firstIndex].icon,
                    label: visibleActions[firstIndex].label,
                    onTap: visibleActions[firstIndex].onTap,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (secondIndex < visibleActions.length)
                  Expanded(
                    child: _QuickActionChip(
                      icon: visibleActions[secondIndex].icon,
                      label: visibleActions[secondIndex].label,
                      onTap: visibleActions[secondIndex].onTap,
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionItem {
  final String optionId;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.optionId,
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _QuickActionChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickActionChip> createState() => _QuickActionChipState();
}

class _QuickActionChipState extends State<_QuickActionChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 - (_pressController.value * 0.05),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: child,
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(widget.icon, color: scheme.onPrimary, size: 18),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: scheme.onPrimaryContainer,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockList extends StatelessWidget {
  final List<ProductModel> products;

  const _LowStockList({required this.products});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: scheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'All stock levels healthy',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final product = products[index];
          final isOutOfStock = product.stockQuantity <= 0;

          return SizedBox(
            width: 160,
            child: Card(
              elevation: 0,
              color: isOutOfStock
                  ? scheme.errorContainer
                  : scheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isOutOfStock
                              ? Icons.warning_rounded
                              : Icons.inventory_2_rounded,
                          size: 16,
                          color: isOutOfStock
                              ? scheme.onErrorContainer
                              : scheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          isOutOfStock ? 'Out of Stock' : l10n.lowStock,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isOutOfStock
                                ? scheme.onErrorContainer
                                : scheme.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      product.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isOutOfStock
                            ? scheme.onErrorContainer
                            : scheme.onTertiaryContainer,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${product.stockQuantity.toStringAsFixed(0)} left',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isOutOfStock
                            ? scheme.onErrorContainer
                            : scheme.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PendingPaymentsList extends StatelessWidget {
  final List<InvoiceModel> invoices;

  const _PendingPaymentsList({required this.invoices});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (invoices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'All payments received',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: invoices.map((invoice) {
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              leading: CircleAvatar(
                backgroundColor: invoice.isOverdue
                    ? theme.colorScheme.errorContainer
                    : theme.colorScheme.tertiaryContainer,
                child: Icon(
                  invoice.isOverdue ? Icons.warning_rounded : Icons.pending_rounded,
                  color: invoice.isOverdue
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onTertiaryContainer,
                  size: 20,
                ),
              ),
              title: Text(
                invoice.customerName,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${invoice.invoiceNumber} • ${DateFormatter.dayMonthYear(invoice.date)}',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(invoice.totalAmount - invoice.amountPaid),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  StatusBadge(
                    status: invoice.isOverdue
                        ? l10n.overdue
                        : invoice.paymentStatus,
                  ),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InvoiceDetailScreen(invoice: invoice),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InvoiceListTile extends StatelessWidget {
  final InvoiceModel invoice;

  const _InvoiceListTile({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: invoice.paymentStatus == 'Paid'
              ? theme.colorScheme.secondaryContainer
              : invoice.isOverdue
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.tertiaryContainer,
          child: Icon(
            invoice.paymentStatus == 'Paid'
                ? Icons.check_circle_rounded
                : invoice.isOverdue
                    ? Icons.warning_rounded
                    : Icons.pending_rounded,
            color: invoice.paymentStatus == 'Paid'
                ? theme.colorScheme.onSecondaryContainer
                : invoice.isOverdue
                    ? theme.colorScheme.onErrorContainer
                    : theme.colorScheme.onTertiaryContainer,
            size: 20,
          ),
        ),
        title: Text(
          invoice.customerName,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${invoice.invoiceNumber} • ${DateFormatter.dayMonthYear(invoice.date)}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(invoice.totalAmount),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            StatusBadge(status: invoice.paymentStatus),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InvoiceDetailScreen(invoice: invoice),
          ),
        ),
      ),
    );
  }
}
