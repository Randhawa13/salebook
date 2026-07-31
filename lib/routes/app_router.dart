import 'package:flutter/material.dart';
import '../presentation/screens/splash_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/setup_company_screen.dart';
import '../presentation/screens/dashboard/dashboard_screen.dart';
import '../presentation/screens/customers/customer_list_screen.dart';
import '../presentation/screens/customers/add_customer_screen.dart';
import '../presentation/screens/products/product_list_screen.dart';
import '../presentation/screens/products/add_product_screen.dart';
import '../presentation/screens/invoices/invoice_list_screen.dart';
import '../presentation/screens/invoices/create_invoice_screen.dart';
import '../presentation/screens/invoices/invoice_detail_screen.dart';
import '../presentation/screens/reports/sales_report_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';
import '../presentation/screens/subscription/buy_plan_screen.dart';
import '../presentation/screens/purchases/purchase_list_screen.dart';
import '../presentation/screens/purchases/create_purchase_screen.dart';
import '../presentation/screens/purchases/purchase_detail_screen.dart';
import '../presentation/screens/printer/bluetooth_printer_screen.dart';
import '../presentation/screens/reports/balance_sheet_screen.dart';
import '../presentation/screens/reports/gst_export_screen.dart';
import '../presentation/screens/ocr/ocr_scan_screen.dart';
import '../presentation/screens/reports/daily_sales_screen.dart';
import '../presentation/screens/reports/monthly_profit_screen.dart';
import '../presentation/screens/reports/best_products_screen.dart';
import '../presentation/screens/reports/stock_movement_screen.dart';
import '../presentation/screens/invoices/eway_bill_screen.dart';

/// Shared duration for all page transitions.
const Duration _kTransitionDuration = Duration(milliseconds: 280);

/// Material 3 shared-axis / fade-slide page transition.
class _M3PageRoute<T> extends MaterialPageRoute<T> {
  _M3PageRoute({required super.builder, super.settings})
      : super(
          maintainState: true,
          fullscreenDialog: false,
        );

  @override
  Duration get transitionDuration => _kTransitionDuration;

  @override
  Duration get reverseTransitionDuration => _kTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final secondaryCurved = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.04, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.04, 0.0),
          ).animate(secondaryCurved),
          child: child,
        ),
      ),
    );
  }
}

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String setupCompany = '/setup-company';
  static const String dashboard = '/dashboard';
  static const String customers = '/customers';
  static const String addCustomer = '/add-customer';
  static const String products = '/products';
  static const String addProduct = '/add-product';
  static const String invoices = '/invoices';
  static const String createInvoice = '/create-invoice';
  static const String invoiceDetail = '/invoice-detail';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String buyPlan = '/buy-plan';
  static const String purchases = '/purchases';
  static const String createPurchase = '/create-purchase';
  static const String purchaseDetail = '/purchase-detail';
  static const String bluetoothPrinter = '/bluetooth-printer';
  static const String balanceSheet = '/balance-sheet';
  static const String gstExport = '/gst-export';
  static const String ocrScan = '/ocr-scan';
  static const String dailySales = '/daily-sales';
  static const String monthlyProfit = '/monthly-profit';
  static const String bestProducts = '/best-products';
  static const String stockMovement = '/stock-movement';
  static const String ewayBill = '/eway-bill';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _M3PageRoute(builder: (_) => const SplashScreen());
      case login:
        return _M3PageRoute(builder: (_) => const LoginScreen());
      case setupCompany:
        return _M3PageRoute(builder: (_) => const SetupCompanyScreen());
      case dashboard:
        return _M3PageRoute(builder: (_) => const DashboardScreen());
      case customers:
        return _M3PageRoute(builder: (_) => const CustomerListScreen());
      case addCustomer:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => AddCustomerScreen(customer: args?['customer']),
        );
      case products:
        return _M3PageRoute(builder: (_) => const ProductListScreen());
      case addProduct:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => AddProductScreen(product: args?['product']),
        );
      case invoices:
        return _M3PageRoute(builder: (_) => const InvoiceListScreen());
      case createInvoice:
        return _M3PageRoute(builder: (_) => const CreateInvoiceScreen());
      case invoiceDetail:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => InvoiceDetailScreen(invoice: args?['invoice']),
        );
      case reports:
        return _M3PageRoute(builder: (_) => const SalesReportScreen());
      case settings:
        return _M3PageRoute(builder: (_) => const SettingsScreen());
      case buyPlan:
        return _M3PageRoute(builder: (_) => const BuyPlanScreen());
      case purchases:
        return _M3PageRoute(builder: (_) => const PurchaseListScreen());
      case createPurchase:
        return _M3PageRoute(builder: (_) => const CreatePurchaseScreen());
      case purchaseDetail:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => PurchaseDetailScreen(purchase: args?['purchase']),
        );
      case bluetoothPrinter:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => BluetoothPrinterScreen(
            invoice: args?['invoice'],
            company: args!['company'],
          ),
        );
      case balanceSheet:
        return _M3PageRoute(builder: (_) => const BalanceSheetScreen());
      case gstExport:
        return _M3PageRoute(builder: (_) => const GstExportScreen());
      case ocrScan:
        return _M3PageRoute(builder: (_) => const OcrScanScreen());
      case dailySales:
        return _M3PageRoute(builder: (_) => const DailySalesScreen());
      case monthlyProfit:
        return _M3PageRoute(builder: (_) => const MonthlyProfitScreen());
      case bestProducts:
        return _M3PageRoute(builder: (_) => const BestProductsScreen());
      case stockMovement:
        return _M3PageRoute(builder: (_) => const StockMovementScreen());
      case ewayBill:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _M3PageRoute(
          builder: (_) => EwayBillScreen(invoice: args?['invoice']),
        );
      default:
        return _M3PageRoute(builder: (_) => const DashboardScreen());
    }
  }
}
