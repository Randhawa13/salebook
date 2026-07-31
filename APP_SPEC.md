# SaleBook — Complete Application Specification

> This document describes the **SaleBook** Flutter application in enough detail for an AI or developer to recreate it. It covers the architecture, data models, state management, UI flows, business rules, and build instructions.

---

## 1. Overview

**SaleBook** is a mobile-first GST/VAT billing and inventory management app for small businesses. It works offline using a local Hive database and optionally syncs to Firebase when the user signs in with Google.

### Core value proposition
- Create invoices, quotations, purchase invoices, credit notes, debit notes, delivery challans, and expenses.
- Track customers, products, stock, and payments.
- Generate PDFs, share them, and print via standard or Bluetooth thermal printers.
- Country-aware tax: India (GST with CGST/SGST/IGST) and UAE (VAT).
- Localized UI: English, Hindi, Punjabi.

### Platforms
- Primary: Android and iOS.
- Secondary: Web, macOS, Windows, Linux (UI compiles but some plugins are mobile-only).

---

## 2. Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.41+ (Dart 3.11+) |
| State management | `flutter_riverpod` |
| Local DB | `hive` + `hive_flutter` |
| Cloud auth | Firebase Auth (Google Sign-In) |
| Cloud DB | Cloud Firestore (optional sync) |
| PDF / print | `pdf`, `printing`, `qr_flutter`, `barcode_widget` |
| Excel export | `excel` |
| Scanning | `mobile_scanner` (barcode/QR), `google_mlkit_text_recognition` (OCR) |
| Charts | `fl_chart` |
| Bluetooth printer | `bluetooth_print` |
| Notifications | `flutter_local_notifications` |
| Localization | `flutter_localizations`, `intl`, ARB files |
| Icons / images | `flutter_svg`, `google_fonts` |

### Dependencies (`pubspec.yaml`)
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: ^0.20.2
  cupertino_icons: ^1.0.8
  google_fonts: ^6.2.1
  flutter_svg: ^2.0.10
  flutter_riverpod: ^2.5.1
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.3
  pdf: ^3.10.8
  printing: ^5.12.0
  excel: ^4.0.6
  qr_flutter: ^4.1.0
  barcode_widget: ^2.0.4
  mobile_scanner: ^6.0.2
  fl_chart: ^0.68.0
  uuid: ^4.4.0
  share_plus: ^9.0.0
  image_picker: ^1.1.2
  image: ^4.1.3
  permission_handler: ^11.3.1
  url_launcher: ^6.2.6
  http: ^1.2.2
  shared_preferences: ^2.2.3
  flutter_local_notifications: ^17.2.2
  timezone: ^0.9.4
  bluetooth_print: ^4.3.0
  google_mlkit_text_recognition: ^0.14.0
  google_sign_in: ^6.2.1
  crypto: ^3.0.6
  firebase_core: ^3.4.0
  firebase_auth: ^5.2.0
  cloud_firestore: ^5.4.0
  json_annotation: ^4.9.0
  connectivity_plus: ^7.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.9
  hive_generator: ^2.0.1
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.3
  json_serializable: ^6.8.0
```

---

## 3. Architecture

The project follows a **layered architecture** under `lib/`:

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # MaterialApp + ProviderScope
├── firebase_options.dart        # Firebase configuration (generated)
├── core/                        # Reusable business-agnostic code
│   ├── constants/               # Colors, spacing, radius, theme, strings
│   ├── country/                 # Country/tax regime configs (IN, AE)
│   ├── extensions/              # Dart/Flutter extension methods
│   └── utils/                   # Formatters, calculators, helpers
├── data/
│   ├── local/                   # DatabaseService, backup/sync helpers
│   ├── models/                  # Hive data models
│   └── enums/                   # Enum types
├── domain/
│   ├── providers/               # Riverpod state notifiers
│   └── services/                # Domain services (auth, backup, OCR, etc.)
├── generated/                   # AppLocalizations (generated)
├── l10n/                        # ARB translation files
├── presentation/
│   ├── screens/                 # UI screens by feature
│   └── widgets/                 # Shared widgets
└── routes/
    └── app_router.dart          # Central routing + page transitions
```

### State management
- Use `flutter_riverpod`.
- Most providers are `StateNotifierProvider<T, Model?>` or `StateNotifierProvider<T, List<Model>>`.
- Providers read/write through `DatabaseService`.

---

## 4. Country & Tax Configuration

Countries are configured via `CountryConfig` in `lib/core/country/`.

### `CountryConfig` fields
```dart
class CountryConfig {
  final String countryCode;          // 'IN' or 'AE'
  final String name;                 // 'India' / 'United Arab Emirates'
  final String currencyCode;         // 'INR' / 'AED'
  final String currencySymbol;       // '₹' / 'AED'
  final String? alternateCurrencySymbol;
  final int decimalDigits;
  final TaxRegime defaultTaxRegime;  // gst / vat
  final double defaultTaxRate;       // 18.0 / 5.0
  final List<TaxRegime> supportedTaxRegimes;
  final String taxRegistrationLabel; // 'GSTIN' / 'TRN'
  final RegExp? taxRegistrationPattern;
  final String? taxRegistrationError;
  final String? tradeLicenseLabel;
  final bool usesStates;
  final bool usesEmirates;
  final List<String> regions;        // Indian states / Emirates
  final String locale;               // 'en_IN' / 'en_AE'
  final bool supportsPaymentQr;
}
```

### Tax regimes
```dart
enum TaxRegime { gst, vat, none }
```

### India config (`india_config.dart`)
- Tax regime: GST
- Default rate: 18%
- Tax registration label: GSTIN
- Regions: 27 Indian states
- Currency: INR (₹)

### UAE config (`uae_config.dart`)
- Tax regime: VAT
- Default rate: 5%
- Tax registration label: TRN
- Trade license label: Trade License Number
- Regions: 7 Emirates
- Currency: AED

---

## 5. Data Models

All models are annotated with `@HiveType` and use `@HiveField(index)` for persistence. They also support JSON serialization where noted.

### CompanyModel (`typeId: 0`)
| HiveField | Field | Type | Default |
|-----------|-------|------|---------|
| 0 | id | String | required |
| 1 | name | String | required |
| 2 | gstin | String? | |
| 3 | address | String? | |
| 4 | phone | String? | |
| 5 | email | String? | |
| 6 | logoPath | String? | |
| 7 | bankName | String? | |
| 8 | bankAccount | String? | |
| 9 | ifscCode | String? | |
| 10 | upiId | String? | |
| 11 | termsAndConditions | List<String> | [] |
| 12 | state | String? | |
| 13 | pincode | String? | |
| 14 | createdAt | DateTime | required |
| 15 | updatedAt | DateTime | required |
| 16 | whatsappLink | String? | |
| 17 | instagramLink | String? | |
| 18 | facebookLink | String? | |
| 19 | youtubeLink | String? | |
| 20 | termsText | String? | |
| 21 | invoiceStyle | InvoiceStyle? | |
| 22 | countryCode | String | 'IN' |
| 23 | taxRegimeCode | String | 'gst' |
| 24 | currencyCode | String | 'INR' |
| 25 | currencySymbol | String? | |
| 26 | ownerName | String? | |
| 27 | tradeLicenseNumber | String? | |
| 28 | taxRegistrationNumber | String? | |
| 29 | emirate | String? | |
| 30 | website | String? | |
| 31 | logoUrl | String? | |

### CustomerModel (`typeId: 1`)
- id, name, phone, email, address, gstin, balance, state, city, pincode, isSupplier, countryCode, taxRegistrationNumber, emirate

### ProductModel (`typeId: 2`)
- id, name, description, hsnCode, purchasePrice, salePrice, stockQuantity, unit, gstRate (default 18), barcode, lowStockAlert, category, batchNumber, expiryDate, vatRate (default 5)

### InvoiceModel (`typeId: 4`)
- id, invoiceNumber, customerId, customerName, customerGstin, items (List<InvoiceItemModel>), subTotal, totalCgst, totalSgst, totalIgst, totalAmount, discount, roundOff, paymentStatus, amountPaid, isGstInvoice, invoiceType ('Tax Invoice', 'Quotation', 'Proforma Invoice'), gstType, totalVat, countryCode, currencyCode, taxRegimeCode, plus date/dueDate/notes/terms

### InvoiceItemModel (`typeId: 3`)
- productId, productName, quantity, rate, gstRate, amount, cgst, sgst, igst, totalAmount, hsnCode, discount, vatAmount, vatRate, taxAmount, taxRate

### PurchaseInvoiceModel (`typeId: 11`)
- Similar to InvoiceModel but for purchases; supplierName, supplierGstin, etc.

### ExpenseModel (`typeId: 5`)
- id, title, description, amount, date, category, isGstExpense, gstAmount, gstin, vendorName

### CreditNoteModel / DebitNoteModel (`typeId: 12 / 13`)
- Credit/debit notes linked to original invoices/purchases with tax totals and country/currency codes.

### DeliveryChallanModel (`typeId: 15`)
- challanNumber, customerId, customerName, date, items (InvoiceItemModel), vehicleNumber, driverName, deliveryAddress, status, invoiceId

### CategoryModel (`typeId: 6`)
- id, name, type ('product' | 'expense'), createdAt

### StockAdjustmentModel (`typeId: 14`)
- id, productId, productName, date, quantity, type ('increase' | 'decrease'), reason, createdAt

### AuditLogModel (`typeId: 16`)
- id, action, entityType, entityId, timestamp, checksum, userId

### SyncMetadata (`typeId: 17`)
- id, collection, docId, operation, timestamp, synced

### Enums
```dart
enum TaxRegime { gst, vat, none }
enum GstType { cgstSgst, igst, none }
enum VatType { inclusive, exclusive, zeroRated, exempt }
enum InvoiceType { taxInvoice, proformaInvoice, quotation, deliveryChallan, creditNote, debitNote }
enum InvoiceStyle { classic, modern, minimal, professional }
```

---

## 6. Database Service

`DatabaseService` is a singleton that initializes Hive and exposes typed boxes.

### Initialization flow
1. `main.dart` calls `await DatabaseService().init()` before `runApp()`.
2. Registers Hive adapters for all models.
3. Opens all boxes in parallel.
4. Seeds default categories and a default company if boxes are empty.
5. Watches boxes for backup-dirty tracking and sync metadata.

### Exposed boxes
`companyBox`, `customerBox`, `productBox`, `invoiceBox`, `purchaseInvoiceBox`, `expenseBox`, `categoryBox`, `creditNoteBox`, `debitNoteBox`, `stockAdjustmentBox`, `deliveryChallanBox`, `auditLogBox`, `syncMetadataBox`.

---

## 7. Key Business Logic

### Tax calculation (`core/utils/tax_calculator.dart`)
- `calculateInvoice(items, invoiceDiscount, params)` returns `CalculatedInvoice`.
- Supports GST (CGST+SGST / IGST) and VAT (inclusive/exclusive/zero-rated/exempt).
- Aggregates line totals, discounts, round-off, and tax breakdown.

### Currency formatting (`core/utils/currency_formatter.dart`)
- Reads current country from `CompanyNotifier`.
- Formats amounts using `NumberFormat.currency` with the country's locale and symbol.

### Invoice numbering (`DatabaseService`)
- `generateInvoiceNumber(prefix)` → `INV-YYMM-0001`
- `generatePurchaseNumber()` → `PUR-YYMM-0001`
- `generateCustomerCode()` → `CUST-0001`
- `generateProductCode()` → `PROD-0001`

### PDF generation (`core/utils/pdf_generator.dart`)
- Builds PDFs for invoices/quotations.
- 4 visual styles: classic, modern, minimal, professional.
- Uses `pdf` + `Printing.layoutPdf` / `sharePdf`.
- Includes company header, bill-to, items table, tax totals, QR codes, notes, terms.

### Thermal printing (`core/utils/thermal_printer_service.dart`)
- ESC/POS receipt format for 58mm / 80mm Bluetooth printers.

---

## 8. UI Screens

### Authentication & onboarding
- `SplashScreen` — logo animation, initializes DB/notifications/auth, routes to login/setup/dashboard.
- `LoginScreen` — Google Sign-In with terms acceptance, gradient background.
- `SetupCompanyScreen` — create company profile, pick country, tax regime, currency.

### Dashboard
- `DashboardScreen` — summary cards (sales, receivables, unpaid), quick actions, recent invoices, charts.

### Customers
- `CustomerListScreen` — searchable list, balance, add/edit.
- `AddCustomerScreen` — form with country-aware GSTIN/TRN and state/emirate fields.
- `CustomerLedgerScreen` — transaction history for a customer.

### Products
- `ProductListScreen` — inventory list with low-stock alerts.
- `AddProductScreen` — product form with HSN, GST/VAT rate, purchase/sale price, stock.
- `ProductPickerScreen` — searchable picker used in invoices.

### Invoices & quotations
- `InvoiceListScreen` — list with status filters.
- `CreateInvoiceScreen` — create/edit invoice or quotation, add items, discounts, tax, notes.
- `InvoiceDetailScreen` — view, print, share, record payment, delete.
- `QuotationListScreen` / `QuotationDetailScreen` — quotations convertible to invoices.
- `EwayBillScreen` — generate E-Way Bill / E-Invoice JSON for India.

### Purchases
- `PurchaseListScreen`, `CreatePurchaseScreen`, `PurchaseDetailScreen`.

### Credit / Debit notes
- `CreditNoteListScreen`, `AddCreditNoteScreen`, `CreditNoteDetailScreen`.
- `DebitNoteListScreen`, `AddDebitNoteScreen`, `DebitNoteDetailScreen`.

### Delivery challans
- `DeliveryChallanListScreen`, `CreateDeliveryChallanScreen`, `DeliveryChallanDetailScreen`.

### Expenses
- `ExpenseListScreen`, `AddExpenseScreen`.

### Reports
- `SalesReportScreen`, `GstSummaryScreen`, `GstExportScreen`, `BalanceSheetScreen`, `DailySalesScreen`, `MonthlyProfitScreen`, `BestProductsScreen`, `StockMovementScreen`, `AuditLogScreen`, `RateCardScreen`.

### Settings
- `SettingsScreen` — company profile, country, language, theme, backup/restore, cloud sync, PIN, subscription, invoice style.

### Subscription
- `BuyPlanScreen` — in-app subscription tiers (Basic/Standard/Premium).

### Printer & OCR
- `BluetoothPrinterScreen` — discover/connect thermal printers.
- `OcrScanScreen` / `CustomCropScreen` — scan supplier bills and extract text.

---

## 9. Routing

Central router: `lib/routes/app_router.dart`.

Routes:
```dart
/                  -> SplashScreen
/login             -> LoginScreen
/setup-company     -> SetupCompanyScreen
/dashboard         -> DashboardScreen
/customers         -> CustomerListScreen
/add-customer      -> AddCustomerScreen
/products          -> ProductListScreen
/add-product       -> AddProductScreen
/invoices          -> InvoiceListScreen
/create-invoice    -> CreateInvoiceScreen
/invoice-detail    -> InvoiceDetailScreen
/purchases         -> PurchaseListScreen
/create-purchase   -> CreatePurchaseScreen
/purchase-detail   -> PurchaseDetailScreen
/reports           -> SalesReportScreen
/settings          -> SettingsScreen
/buy-plan          -> BuyPlanScreen
/bluetooth-printer -> BluetoothPrinterScreen
/balance-sheet     -> BalanceSheetScreen
/gst-export        -> GstExportScreen
/ocr-scan          -> OcrScanScreen
/daily-sales       -> DailySalesScreen
/monthly-profit    -> MonthlyProfitScreen
/best-products     -> BestProductsScreen
/stock-movement    -> StockMovementScreen
/eway-bill         -> EwayBillScreen
```

All routes use a custom `_M3PageRoute` with a 280ms fade-slide transition.

---

## 10. Localization

- ARB files in `lib/l10n/`: `app_en.arb`, `app_hi.arb`, `app_pa.arb`.
- Generated classes in `lib/generated/app_localizations*.dart`.
- Supported locales: English (`en`), Hindi (`hi`), Punjabi (`pa`).
- Locale managed by `LocaleNotifier` (`lib/domain/providers/locale_provider.dart`).
- Bill/PDF language can be forced independently via `BillLanguageNotifier`.

---

## 11. Theming

- `AppTheme` in `lib/core/constants/app_theme.dart`.
- Material 3 light and dark themes.
- Custom color roles using `AppColors` (primary blue palette).
- Uses `GoogleFonts.inter` for typography (with system fallback if offline).

---

## 12. Services

### AuthService (`domain/services/auth_service.dart`)
- Singleton wrapping `FirebaseAuth` + `GoogleSignIn`.
- Methods: `signInWithGoogle`, `signOut`, `isSignedIn`, `currentUser`.

### CloudBackupService (`domain/services/cloud_backup_service.dart`)
- Backs up/restores Hive data to/from Cloud Firestore.
- Only active when user is signed in.

### JsonBackupService (`domain/services/json_backup_service.dart`)
- Local JSON export/import of all data.

### CsvExportService (`domain/services/csv_export_service.dart`)
- Exports invoices to CSV with country-aware headers.

### GstExcelExporter (`core/utils/gst_excel_exporter.dart`)
- GSTR-1 / GSTR-3B Excel exports for India.

### LocalNotificationService (`domain/services/notification_service.dart`)
- Schedules due-date and overdue reminders.
- Uses `flutter_local_notifications` + `timezone`.

### ReminderService (`domain/services/reminder_service.dart`)
- Reschedules all reminders on app launch.

### PinService (`domain/services/pin_service.dart`)
- 4-digit PIN protection for deletions.

### OcrParser (`core/utils/ocr_parser.dart`)
- Parses scanned supplier bill text into vendor/amount/date.

### Audit logging
- `AuditLogService` records create/update/delete events with checksums for tamper detection.

---

## 13. Firebase Configuration

The app uses Firebase for authentication and optional cloud backup.

### Required Firebase products
- Firebase Authentication (Google provider)
- Cloud Firestore

### Platform setup
- **Android**: `android/app/google-services.json`
- **iOS**: `ios/Runner/GoogleService-Info.plist`
- **Web/macOS/Windows/Linux**: use `firebase_options.dart` generated by FlutterFire CLI.

### Notes
- Android and iOS use native config files; other platforms use Dart options.
- `main.dart` initializes Firebase before `runApp()`.
- Cloud backup is optional; the app works fully offline without sign-in.

---

## 14. Build & Run Instructions

### Prerequisites
- Flutter SDK 3.41 or newer
- Dart 3.11 or newer
- Android Studio / Xcode for mobile builds
- Firebase project configured (optional for offline-only use)

### Setup
```bash
# Clone the repo
cd salebook

# Install dependencies
flutter pub get

# Generate Hive adapters, localizations, and JSON serializers
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n

# Run on a connected device
flutter run
```

### Build release APK
```bash
flutter build apk --release
```

### Build app bundle
```bash
flutter build appbundle --release
```

---

## 15. Key Design Decisions

1. **Offline-first**: All business data lives in Hive. Firebase is only for auth and optional cloud sync.
2. **Single company**: The app assumes one active company (`companyBox.values.first`).
3. **Country-aware labels**: Tax labels (GST/VAT/CGST/SGST/IGST), registration labels (GSTIN/TRN), and currency symbols are driven by `CountryRegistry` and `AppLocalizations`, not hardcoded.
4. **Invoice model reuse**: Quotations, proforma invoices, credit notes, and debit notes reuse `InvoiceModel` with different `invoiceType`.
5. **Shared item model**: `InvoiceItemModel` is used by invoices, purchases, credit notes, debit notes, and delivery challans.
6. **Tamper detection**: Audit logs with checksums verify invoice integrity.
7. **Subscription gating**: Some reports/features are gated by subscription tier managed in `BuyPlanScreen`.

---

## 16. Known Limitations / Platform Notes

- Google Fonts downloads fonts on first launch; offline fallback may use system fonts.
- Thermal printing and OCR are mobile-only.
- Web build cannot use `dart:isolate`; some plugins (notifications, Bluetooth) are mobile-only.
- macOS/iOS builds require complete Xcode setup and CocoaPods.
- Google Play Services errors on some test devices are environment-specific and don't affect core offline functionality.

---

## 17. File Inventory (important files)

```
lib/main.dart
lib/app.dart
lib/firebase_options.dart
lib/core/constants/app_colors.dart
lib/core/constants/app_spacing.dart
lib/core/constants/app_radius.dart
lib/core/constants/app_theme.dart
lib/core/constants/app_strings.dart
lib/core/country/country_config.dart
lib/core/country/country_registry.dart
lib/core/country/india_config.dart
lib/core/country/uae_config.dart
lib/core/country/tax_regime.dart
lib/core/utils/tax_calculator.dart
lib/core/utils/currency_formatter.dart
lib/core/utils/date_formatter.dart
lib/core/utils/pdf_generator.dart
lib/core/utils/thermal_printer_service.dart
lib/core/utils/tax_label_helper.dart
lib/data/local/database_service.dart
lib/data/models/company_model.dart
lib/data/models/customer_model.dart
lib/data/models/product_model.dart
lib/data/models/invoice_model.dart
lib/data/models/invoice_item_model.dart
lib/data/models/purchase_invoice_model.dart
lib/data/models/expense_model.dart
lib/data/models/credit_note_model.dart
lib/data/models/debit_note_model.dart
lib/data/models/delivery_challan_model.dart
lib/data/models/category_model.dart
lib/data/models/stock_adjustment_model.dart
lib/data/models/audit_log_model.dart
lib/data/models/sync_metadata.dart
lib/domain/providers/company_provider.dart
lib/domain/providers/customer_provider.dart
lib/domain/providers/product_provider.dart
lib/domain/providers/invoice_provider.dart
lib/domain/providers/purchase_provider.dart
lib/domain/providers/expense_provider.dart
lib/domain/providers/auth_provider.dart
lib/domain/providers/theme_provider.dart
lib/domain/providers/locale_provider.dart
lib/domain/providers/bill_language_provider.dart
lib/domain/services/auth_service.dart
lib/domain/services/cloud_backup_service.dart
lib/domain/services/json_backup_service.dart
lib/domain/services/notification_service.dart
lib/routes/app_router.dart
l10n.yaml
pubspec.yaml
```

---

## 18. How to Recreate

1. Create a new Flutter project with `flutter create salebook`.
2. Copy the folder structure above.
3. Add all dependencies from Section 2.
4. Define the Hive models exactly as in Section 5 and run `build_runner`.
5. Implement `DatabaseService` to open boxes and seed defaults.
6. Implement providers in the order: company → customers → products → invoices → purchases → expenses.
7. Build screens following the routing table in Section 9.
8. Implement tax calculator, currency formatter, and PDF generator.
9. Add ARB files and run `flutter gen-l10n`.
10. Configure Firebase (optional) and add platform config files.
11. Run `flutter run` and iterate.
