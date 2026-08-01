import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_pa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('pa'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SaleBook'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Billing & Inventory'**
  String get tagline;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @createInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create Invoice'**
  String get createInvoice;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales;

  /// No description provided for @receivable.
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get receivable;

  /// No description provided for @unpaidBills.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Bills'**
  String get unpaidBills;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @hsnCode.
  ///
  /// In en, this message translates to:
  /// **'HSN Code'**
  String get hsnCode;

  /// No description provided for @purchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get purchasePrice;

  /// No description provided for @salePrice.
  ///
  /// In en, this message translates to:
  /// **'Sale Price'**
  String get salePrice;

  /// No description provided for @stockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get stockQuantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @gstRate.
  ///
  /// In en, this message translates to:
  /// **'GST Rate'**
  String get gstRate;

  /// No description provided for @vatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT Rate'**
  String get vatRate;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get lowStockAlert;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @companyProfile.
  ///
  /// In en, this message translates to:
  /// **'Company Profile'**
  String get companyProfile;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupRestore;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @punjabi.
  ///
  /// In en, this message translates to:
  /// **'Punjabi'**
  String get punjabi;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @recentInvoices.
  ///
  /// In en, this message translates to:
  /// **'Recent Invoices'**
  String get recentInvoices;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @quotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get quotations;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @newInvoice.
  ///
  /// In en, this message translates to:
  /// **'New Invoice'**
  String get newInvoice;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @scanToPay.
  ///
  /// In en, this message translates to:
  /// **'Scan to Pay via UPI'**
  String get scanToPay;

  /// No description provided for @openPaymentLink.
  ///
  /// In en, this message translates to:
  /// **'Open payment link'**
  String get openPaymentLink;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @connectWithUs.
  ///
  /// In en, this message translates to:
  /// **'Connect With Us'**
  String get connectWithUs;

  /// No description provided for @receivePayment.
  ///
  /// In en, this message translates to:
  /// **'Receive Payment'**
  String get receivePayment;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet'**
  String get noInvoices;

  /// No description provided for @createFirstInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create your first invoice'**
  String get createFirstInvoice;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProducts;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomers;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases yet'**
  String get noPurchases;

  /// No description provided for @noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpenses;

  /// No description provided for @paymentDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Payment Due Tomorrow'**
  String get paymentDueTomorrow;

  /// No description provided for @paymentDueToday.
  ///
  /// In en, this message translates to:
  /// **'Payment Due Today'**
  String get paymentDueToday;

  /// No description provided for @overduePayment.
  ///
  /// In en, this message translates to:
  /// **'Overdue Payment'**
  String get overduePayment;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @checkDuePayments.
  ///
  /// In en, this message translates to:
  /// **'Check Due Payments'**
  String get checkDuePayments;

  /// No description provided for @paymentReminders.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminders'**
  String get paymentReminders;

  /// No description provided for @rescheduleAllReminders.
  ///
  /// In en, this message translates to:
  /// **'Reschedule All Reminders'**
  String get rescheduleAllReminders;

  /// No description provided for @autoRemindDue.
  ///
  /// In en, this message translates to:
  /// **'Auto-remind for due invoices'**
  String get autoRemindDue;

  /// No description provided for @notifyOverdueNow.
  ///
  /// In en, this message translates to:
  /// **'Notify for overdue invoices now'**
  String get notifyOverdueNow;

  /// No description provided for @allRemindersRescheduled.
  ///
  /// In en, this message translates to:
  /// **'All reminders rescheduled'**
  String get allRemindersRescheduled;

  /// No description provided for @duePaymentNotificationsSent.
  ///
  /// In en, this message translates to:
  /// **'Due payment notifications sent'**
  String get duePaymentNotificationsSent;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied'**
  String get notificationPermissionDenied;

  /// No description provided for @pinProtection.
  ///
  /// In en, this message translates to:
  /// **'PIN Protection'**
  String get pinProtection;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set 4-Digit PIN'**
  String get setPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @pinMustBe4Digits.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4 digits'**
  String get pinMustBe4Digits;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinsDoNotMatch;

  /// No description provided for @pinProtectionEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN protection enabled'**
  String get pinProtectionEnabled;

  /// No description provided for @pinProtectionDisabled.
  ///
  /// In en, this message translates to:
  /// **'PIN protection disabled'**
  String get pinProtectionDisabled;

  /// No description provided for @requirePinForDeletions.
  ///
  /// In en, this message translates to:
  /// **'Require PIN for deletions'**
  String get requirePinForDeletions;

  /// No description provided for @auditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get auditLog;

  /// No description provided for @tamperCheck.
  ///
  /// In en, this message translates to:
  /// **'Tamper Check'**
  String get tamperCheck;

  /// No description provided for @verifyInvoiceIntegrity.
  ///
  /// In en, this message translates to:
  /// **'Verify invoice integrity'**
  String get verifyInvoiceIntegrity;

  /// No description provided for @thisInvoiceIsLocked.
  ///
  /// In en, this message translates to:
  /// **'This invoice is locked and cannot be edited'**
  String get thisInvoiceIsLocked;

  /// No description provided for @tamperedInvoiceWarning.
  ///
  /// In en, this message translates to:
  /// **'WARNING: This invoice may have been tampered with!'**
  String get tamperedInvoiceWarning;

  /// No description provided for @allInvoicesValid.
  ///
  /// In en, this message translates to:
  /// **'All invoices are valid'**
  String get allInvoicesValid;

  /// No description provided for @tamperedInvoicesFound.
  ///
  /// In en, this message translates to:
  /// **'Tampered invoices found!'**
  String get tamperedInvoicesFound;

  /// No description provided for @invoiceStyle.
  ///
  /// In en, this message translates to:
  /// **'Invoice Style'**
  String get invoiceStyle;

  /// No description provided for @chooseInvoiceLook.
  ///
  /// In en, this message translates to:
  /// **'Choose how your invoices look'**
  String get chooseInvoiceLook;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @emirate.
  ///
  /// In en, this message translates to:
  /// **'Emirate'**
  String get emirate;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @pincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincode;

  /// No description provided for @upiId.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get upiId;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @gstApplicable.
  ///
  /// In en, this message translates to:
  /// **'GST Applicable'**
  String get gstApplicable;

  /// No description provided for @applyCgstSgst.
  ///
  /// In en, this message translates to:
  /// **'Apply CGST + SGST on items'**
  String get applyCgstSgst;

  /// No description provided for @gstType.
  ///
  /// In en, this message translates to:
  /// **'GST Type'**
  String get gstType;

  /// No description provided for @placeOfSupply.
  ///
  /// In en, this message translates to:
  /// **'Place of Supply'**
  String get placeOfSupply;

  /// No description provided for @cgstSgst.
  ///
  /// In en, this message translates to:
  /// **'CGST + SGST'**
  String get cgstSgst;

  /// No description provided for @igst.
  ///
  /// In en, this message translates to:
  /// **'IGST'**
  String get igst;

  /// No description provided for @noGst.
  ///
  /// In en, this message translates to:
  /// **'No GST'**
  String get noGst;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @expenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Title'**
  String get expenseTitle;

  /// No description provided for @supplierName.
  ///
  /// In en, this message translates to:
  /// **'Supplier Name'**
  String get supplierName;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get selectCustomer;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addNew;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSync;

  /// No description provided for @loginForCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Login for Cloud Sync'**
  String get loginForCloudSync;

  /// No description provided for @continueWithoutLogin.
  ///
  /// In en, this message translates to:
  /// **'Continue without login'**
  String get continueWithoutLogin;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @loggedOut.
  ///
  /// In en, this message translates to:
  /// **'Logged out'**
  String get loggedOut;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @scanWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with Camera'**
  String get scanWithCamera;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from Gallery'**
  String get pickFromGallery;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get cameraPermissionRequired;

  /// No description provided for @bluetoothPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth and location permissions required'**
  String get bluetoothPermissionRequired;

  /// No description provided for @noDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get noDevicesFound;

  /// No description provided for @availableDevices.
  ///
  /// In en, this message translates to:
  /// **'Available Devices'**
  String get availableDevices;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @testPrint.
  ///
  /// In en, this message translates to:
  /// **'Test Print'**
  String get testPrint;

  /// No description provided for @printInvoice.
  ///
  /// In en, this message translates to:
  /// **'Print Invoice'**
  String get printInvoice;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdf;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as Text'**
  String get shareAsText;

  /// No description provided for @shareViaWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get shareViaWhatsapp;

  /// No description provided for @standardPrinter.
  ///
  /// In en, this message translates to:
  /// **'Standard printer'**
  String get standardPrinter;

  /// No description provided for @thermalPrinter.
  ///
  /// In en, this message translates to:
  /// **'Thermal Printer'**
  String get thermalPrinter;

  /// No description provided for @thermalPrinterDesc.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth ESC/POS receipt printer'**
  String get thermalPrinterDesc;

  /// No description provided for @printPdfA4.
  ///
  /// In en, this message translates to:
  /// **'Print PDF (A4/Letter)'**
  String get printPdfA4;

  /// No description provided for @newScan.
  ///
  /// In en, this message translates to:
  /// **'New Scan'**
  String get newScan;

  /// No description provided for @scanBillInvoice.
  ///
  /// In en, this message translates to:
  /// **'Scan Bill / Invoice'**
  String get scanBillInvoice;

  /// No description provided for @readingText.
  ///
  /// In en, this message translates to:
  /// **'Reading text from document...'**
  String get readingText;

  /// No description provided for @extractedDetails.
  ///
  /// In en, this message translates to:
  /// **'Extracted Details'**
  String get extractedDetails;

  /// No description provided for @fullRecognizedText.
  ///
  /// In en, this message translates to:
  /// **'Full Recognized Text'**
  String get fullRecognizedText;

  /// No description provided for @reCrop.
  ///
  /// In en, this message translates to:
  /// **'Re-Crop'**
  String get reCrop;

  /// No description provided for @ocrFailed.
  ///
  /// In en, this message translates to:
  /// **'OCR failed'**
  String get ocrFailed;

  /// No description provided for @positionBill.
  ///
  /// In en, this message translates to:
  /// **'Position the bill within the frame.'**
  String get positionBill;

  /// No description provided for @dragEdgesCrop.
  ///
  /// In en, this message translates to:
  /// **'Drag edges or corners to crop'**
  String get dragEdgesCrop;

  /// No description provided for @invoiceLocked.
  ///
  /// In en, this message translates to:
  /// **'Invoice Locked'**
  String get invoiceLocked;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// No description provided for @recordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Recorded successfully'**
  String get recordedSuccessfully;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @purchaseInvoices.
  ///
  /// In en, this message translates to:
  /// **'Purchase Invoices'**
  String get purchaseInvoices;

  /// No description provided for @createPurchase.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase'**
  String get createPurchase;

  /// No description provided for @purchaseRate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Rate'**
  String get purchaseRate;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete Expense'**
  String get deleteExpense;

  /// No description provided for @challan.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get challan;

  /// No description provided for @deliveryChallans.
  ///
  /// In en, this message translates to:
  /// **'Delivery Challans'**
  String get deliveryChallans;

  /// No description provided for @createDeliveryChallan.
  ///
  /// In en, this message translates to:
  /// **'Create Delivery Challan'**
  String get createDeliveryChallan;

  /// No description provided for @deleteChallan.
  ///
  /// In en, this message translates to:
  /// **'Delete Challan'**
  String get deleteChallan;

  /// No description provided for @adjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get adjustment;

  /// No description provided for @newAdjustment.
  ///
  /// In en, this message translates to:
  /// **'New Adjustment'**
  String get newAdjustment;

  /// No description provided for @stockAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock Adjustment'**
  String get stockAdjustment;

  /// No description provided for @deleteAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Delete Adjustment'**
  String get deleteAdjustment;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @convert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convert;

  /// No description provided for @convertToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Convert to Invoice'**
  String get convertToInvoice;

  /// No description provided for @quotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get quotation;

  /// No description provided for @createQuotation.
  ///
  /// In en, this message translates to:
  /// **'Create Quotation'**
  String get createQuotation;

  /// No description provided for @deleteQuotation.
  ///
  /// In en, this message translates to:
  /// **'Delete Quotation'**
  String get deleteQuotation;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get validUntil;

  /// No description provided for @eWayBill.
  ///
  /// In en, this message translates to:
  /// **'E-Way Bill'**
  String get eWayBill;

  /// No description provided for @eWayBillNumber.
  ///
  /// In en, this message translates to:
  /// **'E-Way Bill Number'**
  String get eWayBillNumber;

  /// No description provided for @generateJsonGst.
  ///
  /// In en, this message translates to:
  /// **'Generate JSON for GST Portal'**
  String get generateJsonGst;

  /// No description provided for @noteGstUpload.
  ///
  /// In en, this message translates to:
  /// **'Note: Upload JSON to official GST portal for IRN and QR code.'**
  String get noteGstUpload;

  /// No description provided for @gstSummary.
  ///
  /// In en, this message translates to:
  /// **'GST Summary'**
  String get gstSummary;

  /// No description provided for @gstExport.
  ///
  /// In en, this message translates to:
  /// **'GST Export'**
  String get gstExport;

  /// No description provided for @gstInvoice.
  ///
  /// In en, this message translates to:
  /// **'GST Invoice'**
  String get gstInvoice;

  /// No description provided for @gstr3bSummary.
  ///
  /// In en, this message translates to:
  /// **'GSTR-3B SUMMARY'**
  String get gstr3bSummary;

  /// No description provided for @partyOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Party-wise Outstanding'**
  String get partyOutstanding;

  /// No description provided for @itemWiseProfit.
  ///
  /// In en, this message translates to:
  /// **'Item-wise Profit'**
  String get itemWiseProfit;

  /// No description provided for @inventoryValuation.
  ///
  /// In en, this message translates to:
  /// **'Inventory Valuation'**
  String get inventoryValuation;

  /// No description provided for @rateCard.
  ///
  /// In en, this message translates to:
  /// **'Rate Card'**
  String get rateCard;

  /// No description provided for @balanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get balanceSheet;

  /// No description provided for @dailySales.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales'**
  String get dailySales;

  /// No description provided for @monthlyProfit.
  ///
  /// In en, this message translates to:
  /// **'Monthly Profit'**
  String get monthlyProfit;

  /// No description provided for @bestProducts.
  ///
  /// In en, this message translates to:
  /// **'Best Products'**
  String get bestProducts;

  /// No description provided for @stockMovement.
  ///
  /// In en, this message translates to:
  /// **'Stock Movement'**
  String get stockMovement;

  /// No description provided for @outputGstMinusInputGst.
  ///
  /// In en, this message translates to:
  /// **'Output GST - Input GST'**
  String get outputGstMinusInputGst;

  /// No description provided for @totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get totalAssets;

  /// No description provided for @totalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get totalLiabilities;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'NET WORTH'**
  String get netWorth;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'NET PROFIT'**
  String get netProfit;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'TOTAL EXPENSES'**
  String get totalExpenses;

  /// No description provided for @totalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'TOTAL OUTSTANDING'**
  String get totalOutstanding;

  /// No description provided for @totalProfit.
  ///
  /// In en, this message translates to:
  /// **'TOTAL PROFIT'**
  String get totalProfit;

  /// No description provided for @salesMinusPurchasesMinusExpenses.
  ///
  /// In en, this message translates to:
  /// **'Sales - Purchases - Expenses'**
  String get salesMinusPurchasesMinusExpenses;

  /// No description provided for @assetsEqualsLiabilitiesPlusEquity.
  ///
  /// In en, this message translates to:
  /// **'Assets = Liabilities + Equity'**
  String get assetsEqualsLiabilitiesPlusEquity;

  /// No description provided for @lessTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Less: Total Liabilities'**
  String get lessTotalLiabilities;

  /// No description provided for @accountingEquation.
  ///
  /// In en, this message translates to:
  /// **'Accounting Equation'**
  String get accountingEquation;

  /// No description provided for @dailyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Daily Breakdown'**
  String get dailyBreakdown;

  /// No description provided for @monthlyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Monthly Breakdown'**
  String get monthlyBreakdown;

  /// No description provided for @last30DaysTrend.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days Trend'**
  String get last30DaysTrend;

  /// No description provided for @monthlyPnLTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly P&L Trend'**
  String get monthlyPnLTrend;

  /// No description provided for @allClearNoOutstanding.
  ///
  /// In en, this message translates to:
  /// **'All clear! No outstanding'**
  String get allClearNoOutstanding;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @viewLedger.
  ///
  /// In en, this message translates to:
  /// **'View Ledger'**
  String get viewLedger;

  /// No description provided for @viewFull.
  ///
  /// In en, this message translates to:
  /// **'View Full'**
  String get viewFull;

  /// No description provided for @viewAllChanges.
  ///
  /// In en, this message translates to:
  /// **'View all changes'**
  String get viewAllChanges;

  /// No description provided for @poNumber.
  ///
  /// In en, this message translates to:
  /// **'PO Number'**
  String get poNumber;

  /// No description provided for @batchNumber.
  ///
  /// In en, this message translates to:
  /// **'Batch Number'**
  String get batchNumber;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @mrp.
  ///
  /// In en, this message translates to:
  /// **'MRP'**
  String get mrp;

  /// No description provided for @avgMargin.
  ///
  /// In en, this message translates to:
  /// **'Avg Margin'**
  String get avgMargin;

  /// No description provided for @potentialProfit.
  ///
  /// In en, this message translates to:
  /// **'Potential Profit'**
  String get potentialProfit;

  /// No description provided for @deadStockValue.
  ///
  /// In en, this message translates to:
  /// **'Dead stock value'**
  String get deadStockValue;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get inStock;

  /// No description provided for @noStockAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stock available'**
  String get noStockAvailable;

  /// No description provided for @onlyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Only {count} available in stock'**
  String onlyAvailable(Object count);

  /// No description provided for @noItemsAdded.
  ///
  /// In en, this message translates to:
  /// **'No items added'**
  String get noItemsAdded;

  /// No description provided for @pleaseAddAtLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one item'**
  String get pleaseAddAtLeastOneItem;

  /// No description provided for @pleaseEnterCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Please enter customer name'**
  String get pleaseEnterCustomerName;

  /// No description provided for @pleaseEnterSupplierName.
  ///
  /// In en, this message translates to:
  /// **'Please enter supplier name'**
  String get pleaseEnterSupplierName;

  /// No description provided for @pleaseSelectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please select or add a customer'**
  String get pleaseSelectCustomer;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String added(Object name);

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of stock'**
  String productOutOfStock(Object name);

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment of {amount} recorded'**
  String paymentRecorded(Object amount);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(Object error);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(Object error);

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {path}'**
  String backupSaved(Object path);

  /// No description provided for @importComplete.
  ///
  /// In en, this message translates to:
  /// **'Import complete! Restart app to see changes.'**
  String get importComplete;

  /// No description provided for @clearAllData.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data'**
  String get clearAllData;

  /// No description provided for @clearAllDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all invoices, customers, products, and settings. This action cannot be undone.'**
  String get clearAllDataConfirm;

  /// No description provided for @deleteEverythingPermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete everything permanently'**
  String get deleteEverythingPermanently;

  /// No description provided for @restoreFromCloud.
  ///
  /// In en, this message translates to:
  /// **'Restore from Cloud'**
  String get restoreFromCloud;

  /// No description provided for @restoreFromCloudConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will replace all local data with cloud data. Any unsaved local changes will be lost.'**
  String get restoreFromCloudConfirm;

  /// No description provided for @restoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get restoreComplete;

  /// No description provided for @downloadDataFromFirebase.
  ///
  /// In en, this message translates to:
  /// **'Download data from Firebase'**
  String get downloadDataFromFirebase;

  /// No description provided for @saveAllDataToFirebase.
  ///
  /// In en, this message translates to:
  /// **'Save all data to Firebase'**
  String get saveAllDataToFirebase;

  /// No description provided for @backingUpToCloud.
  ///
  /// In en, this message translates to:
  /// **'Backing up to cloud...'**
  String get backingUpToCloud;

  /// No description provided for @restoringFromCloud.
  ///
  /// In en, this message translates to:
  /// **'Restoring from cloud...'**
  String get restoringFromCloud;

  /// No description provided for @backupComplete.
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get backupComplete;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(Object error);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(Object error);

  /// No description provided for @importingData.
  ///
  /// In en, this message translates to:
  /// **'Importing data...'**
  String get importingData;

  /// No description provided for @exportJsonBackup.
  ///
  /// In en, this message translates to:
  /// **'Export JSON Backup'**
  String get exportJsonBackup;

  /// No description provided for @importJsonBackup.
  ///
  /// In en, this message translates to:
  /// **'Import JSON Backup'**
  String get importJsonBackup;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @enterBackupPath.
  ///
  /// In en, this message translates to:
  /// **'Enter the full file path of the backup:'**
  String get enterBackupPath;

  /// No description provided for @firebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Firebase not configured. Add google-services.json to enable.'**
  String get firebaseNotConfigured;

  /// No description provided for @joinSaleBook.
  ///
  /// In en, this message translates to:
  /// **'Join SaleBook'**
  String get joinSaleBook;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @forQROnInvoices.
  ///
  /// In en, this message translates to:
  /// **'For QR code on invoices'**
  String get forQROnInvoices;

  /// No description provided for @socialMediaLinks.
  ///
  /// In en, this message translates to:
  /// **'Social Media Links'**
  String get socialMediaLinks;

  /// No description provided for @facebookLink.
  ///
  /// In en, this message translates to:
  /// **'Facebook Link'**
  String get facebookLink;

  /// No description provided for @instagramLink.
  ///
  /// In en, this message translates to:
  /// **'Instagram Link'**
  String get instagramLink;

  /// No description provided for @youtubeLink.
  ///
  /// In en, this message translates to:
  /// **'YouTube Link'**
  String get youtubeLink;

  /// No description provided for @whatsappChannelLink.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Channel Link'**
  String get whatsappChannelLink;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @thisIsASupplier.
  ///
  /// In en, this message translates to:
  /// **'This is a Supplier'**
  String get thisIsASupplier;

  /// No description provided for @markIfSupplier.
  ///
  /// In en, this message translates to:
  /// **'Mark if this party is your supplier'**
  String get markIfSupplier;

  /// No description provided for @termsTextOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'Terms Text on Invoice'**
  String get termsTextOnInvoice;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @transporterName.
  ///
  /// In en, this message translates to:
  /// **'Transporter Name'**
  String get transporterName;

  /// No description provided for @toPincode.
  ///
  /// In en, this message translates to:
  /// **'To Pincode'**
  String get toPincode;

  /// No description provided for @fromPincode.
  ///
  /// In en, this message translates to:
  /// **'From Pincode'**
  String get fromPincode;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @selectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select Period'**
  String get selectPeriod;

  /// No description provided for @exportReturns.
  ///
  /// In en, this message translates to:
  /// **'Export Returns'**
  String get exportReturns;

  /// No description provided for @noSalesData.
  ///
  /// In en, this message translates to:
  /// **'No sales data yet'**
  String get noSalesData;

  /// No description provided for @noSalesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded'**
  String get noSalesRecorded;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'No audit logs yet'**
  String get noAuditLogs;

  /// No description provided for @noChallans.
  ///
  /// In en, this message translates to:
  /// **'No challans yet'**
  String get noChallans;

  /// No description provided for @noAdjustments.
  ///
  /// In en, this message translates to:
  /// **'No adjustments yet'**
  String get noAdjustments;

  /// No description provided for @noQuotations.
  ///
  /// In en, this message translates to:
  /// **'No quotations yet'**
  String get noQuotations;

  /// No description provided for @allProductsHaveSales.
  ///
  /// In en, this message translates to:
  /// **'All products have sales!'**
  String get allProductsHaveSales;

  /// No description provided for @itemsWithNoSales.
  ///
  /// In en, this message translates to:
  /// **'{count} items with no sales'**
  String itemsWithNoSales(Object count);

  /// No description provided for @noSlowMovingItems.
  ///
  /// In en, this message translates to:
  /// **'No slow moving items'**
  String get noSlowMovingItems;

  /// No description provided for @noDeadStock.
  ///
  /// In en, this message translates to:
  /// **'No dead stock!'**
  String get noDeadStock;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'collected'**
  String get collected;

  /// No description provided for @overheads.
  ///
  /// In en, this message translates to:
  /// **'Overheads'**
  String get overheads;

  /// No description provided for @stockBought.
  ///
  /// In en, this message translates to:
  /// **'Stock bought'**
  String get stockBought;

  /// No description provided for @makeSurePrinterOn.
  ///
  /// In en, this message translates to:
  /// **'Make sure your printer is on and paired'**
  String get makeSurePrinterOn;

  /// No description provided for @couldNotOpenWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp: {error}'**
  String couldNotOpenWhatsapp(Object error);

  /// No description provided for @noProductFoundBarcode.
  ///
  /// In en, this message translates to:
  /// **'No product found with barcode: {barcode}'**
  String noProductFoundBarcode(Object barcode);

  /// No description provided for @alignBarcodeWithinFrame.
  ///
  /// In en, this message translates to:
  /// **'Align barcode within frame'**
  String get alignBarcodeWithinFrame;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProduct;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantityShort;

  /// No description provided for @scanBill.
  ///
  /// In en, this message translates to:
  /// **'Scan Bill'**
  String get scanBill;

  /// No description provided for @stockAdj.
  ///
  /// In en, this message translates to:
  /// **'Stock Adj.'**
  String get stockAdj;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// No description provided for @itemProfit.
  ///
  /// In en, this message translates to:
  /// **'Item Profit'**
  String get itemProfit;

  /// No description provided for @inventoryVal.
  ///
  /// In en, this message translates to:
  /// **'Inventory Val.'**
  String get inventoryVal;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @rateCardShort.
  ///
  /// In en, this message translates to:
  /// **'Rate Card'**
  String get rateCardShort;

  /// No description provided for @gstReport.
  ///
  /// In en, this message translates to:
  /// **'GST Report'**
  String get gstReport;

  /// No description provided for @gstExportShort.
  ///
  /// In en, this message translates to:
  /// **'GST Export'**
  String get gstExportShort;

  /// No description provided for @dailySalesShort.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales'**
  String get dailySalesShort;

  /// No description provided for @monthlyProfitShort.
  ///
  /// In en, this message translates to:
  /// **'Monthly Profit'**
  String get monthlyProfitShort;

  /// No description provided for @bestProductsShort.
  ///
  /// In en, this message translates to:
  /// **'Best Products'**
  String get bestProductsShort;

  /// No description provided for @stockMove.
  ///
  /// In en, this message translates to:
  /// **'Stock Move'**
  String get stockMove;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance Due'**
  String get balanceDue;

  /// No description provided for @remainingAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining Amount'**
  String get remainingAmount;

  /// No description provided for @invoiceCreated.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} created'**
  String invoiceCreated(Object number);

  /// No description provided for @purchaseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Purchase recorded successfully'**
  String get purchaseRecorded;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @searchProduct.
  ///
  /// In en, this message translates to:
  /// **'Search product...'**
  String get searchProduct;

  /// No description provided for @searchSupplier.
  ///
  /// In en, this message translates to:
  /// **'Search Supplier'**
  String get searchSupplier;

  /// No description provided for @duplicatesFound.
  ///
  /// In en, this message translates to:
  /// **'Duplicates found'**
  String get duplicatesFound;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'No items'**
  String get noItems;

  /// No description provided for @selectExisting.
  ///
  /// In en, this message translates to:
  /// **'Select Existing'**
  String get selectExisting;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get chooseLanguage;

  /// No description provided for @remindersEnabled.
  ///
  /// In en, this message translates to:
  /// **'Reminders enabled'**
  String get remindersEnabled;

  /// No description provided for @remindersDisabled.
  ///
  /// In en, this message translates to:
  /// **'Reminders disabled'**
  String get remindersDisabled;

  /// No description provided for @deleteInvoiceConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete invoice {number} and restore stock quantities.'**
  String deleteInvoiceConfirm(Object number);

  /// No description provided for @deletePurchaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete {number} and reduce stock quantities.'**
  String deletePurchaseConfirm(Object number);

  /// No description provided for @deleteQuotationConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete quotation {number}.'**
  String deleteQuotationConfirm(Object number);

  /// No description provided for @deleteChallanConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete challan {number}.'**
  String deleteChallanConfirm(Object number);

  /// No description provided for @deleteAdjustmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will revert the stock change.'**
  String get deleteAdjustmentConfirm;

  /// No description provided for @convertQuotationConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will create a new invoice from quotation {number}. The quotation will remain saved.'**
  String convertQuotationConfirm(Object number);

  /// No description provided for @createAnyway.
  ///
  /// In en, this message translates to:
  /// **'Create Anyway'**
  String get createAnyway;

  /// No description provided for @duplicateInvoice.
  ///
  /// In en, this message translates to:
  /// **'An invoice {number} for same customer with same amount was already created today. Create anyway?'**
  String duplicateInvoice(Object number);

  /// No description provided for @welcomeBackExclamation.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBackExclamation;

  /// No description provided for @joinSaleBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Join SaleBook'**
  String get joinSaleBookTitle;

  /// No description provided for @createAccountToBackup.
  ///
  /// In en, this message translates to:
  /// **'Create an account to backup your data'**
  String get createAccountToBackup;

  /// No description provided for @loginToSync.
  ///
  /// In en, this message translates to:
  /// **'Login to sync your data to cloud'**
  String get loginToSync;

  /// No description provided for @backupYourDataSecurely.
  ///
  /// In en, this message translates to:
  /// **'Backup your data securely'**
  String get backupYourDataSecurely;

  /// No description provided for @shareAllDataAsJson.
  ///
  /// In en, this message translates to:
  /// **'Share all data as JSON file'**
  String get shareAllDataAsJson;

  /// No description provided for @restoreFromJsonBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from JSON backup file'**
  String get restoreFromJsonBackupFile;

  /// No description provided for @scanBarcodeShort.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcodeShort;

  /// No description provided for @printInvoiceShort.
  ///
  /// In en, this message translates to:
  /// **'Print Invoice'**
  String get printInvoiceShort;

  /// No description provided for @sharePdfShort.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdfShort;

  /// No description provided for @shareTextShort.
  ///
  /// In en, this message translates to:
  /// **'Share as Text'**
  String get shareTextShort;

  /// No description provided for @shareWhatsappShort.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get shareWhatsappShort;

  /// No description provided for @reCropShort.
  ///
  /// In en, this message translates to:
  /// **'Re-Crop'**
  String get reCropShort;

  /// No description provided for @newAdjustmentShort.
  ///
  /// In en, this message translates to:
  /// **'New Adjustment'**
  String get newAdjustmentShort;

  /// No description provided for @newProductShort.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProductShort;

  /// No description provided for @expenseShort.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseShort;

  /// No description provided for @invoiceShort.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceShort;

  /// No description provided for @purchaseShort.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchaseShort;

  /// No description provided for @quotationShort.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get quotationShort;

  /// No description provided for @challanShort.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get challanShort;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @changesWillBeLost.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes will be lost.'**
  String get changesWillBeLost;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get keepEditing;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhone;

  /// No description provided for @invalidGstin.
  ///
  /// In en, this message translates to:
  /// **'Invalid GSTIN'**
  String get invalidGstin;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @old.
  ///
  /// In en, this message translates to:
  /// **'Old'**
  String get old;

  /// No description provided for @modified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get modified;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restored;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get unlocked;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get unverified;

  /// No description provided for @valid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get valid;

  /// No description provided for @invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invalid;

  /// No description provided for @original.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get original;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @template.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get template;

  /// No description provided for @sample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sample;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @default_.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get default_;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @batch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batch;

  /// No description provided for @serial.
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get serial;

  /// No description provided for @pack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get pack;

  /// No description provided for @box.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get box;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @g.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get g;

  /// No description provided for @l.
  ///
  /// In en, this message translates to:
  /// **'l'**
  String get l;

  /// No description provided for @ml.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get ml;

  /// No description provided for @m.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get m;

  /// No description provided for @cm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get cm;

  /// No description provided for @mm.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get mm;

  /// No description provided for @ft.
  ///
  /// In en, this message translates to:
  /// **'ft'**
  String get ft;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInch;

  /// No description provided for @pcs.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get pcs;

  /// No description provided for @dozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get dozen;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'set'**
  String get set;

  /// No description provided for @pair.
  ///
  /// In en, this message translates to:
  /// **'pair'**
  String get pair;

  /// No description provided for @bundle.
  ///
  /// In en, this message translates to:
  /// **'bundle'**
  String get bundle;

  /// No description provided for @roll.
  ///
  /// In en, this message translates to:
  /// **'roll'**
  String get roll;

  /// No description provided for @sheet.
  ///
  /// In en, this message translates to:
  /// **'sheet'**
  String get sheet;

  /// No description provided for @bottle.
  ///
  /// In en, this message translates to:
  /// **'bottle'**
  String get bottle;

  /// No description provided for @packet.
  ///
  /// In en, this message translates to:
  /// **'packet'**
  String get packet;

  /// No description provided for @pouch.
  ///
  /// In en, this message translates to:
  /// **'pouch'**
  String get pouch;

  /// No description provided for @bag.
  ///
  /// In en, this message translates to:
  /// **'bag'**
  String get bag;

  /// No description provided for @packCase.
  ///
  /// In en, this message translates to:
  /// **'case'**
  String get packCase;

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in Full'**
  String get paidInFull;

  /// No description provided for @partiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially Paid'**
  String get partiallyPaid;

  /// No description provided for @notPaid.
  ///
  /// In en, this message translates to:
  /// **'Not Paid'**
  String get notPaid;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refunded;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @converted.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get converted;

  /// No description provided for @taxInvoice.
  ///
  /// In en, this message translates to:
  /// **'Tax Invoice'**
  String get taxInvoice;

  /// No description provided for @proformaInvoice.
  ///
  /// In en, this message translates to:
  /// **'Proforma Invoice'**
  String get proformaInvoice;

  /// No description provided for @billOfSupply.
  ///
  /// In en, this message translates to:
  /// **'Bill of Supply'**
  String get billOfSupply;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @creditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit Note'**
  String get creditNote;

  /// No description provided for @debitNote.
  ///
  /// In en, this message translates to:
  /// **'Debit Note'**
  String get debitNote;

  /// No description provided for @ledger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledger;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @cheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get cheque;

  /// No description provided for @upi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get upi;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @netBanking.
  ///
  /// In en, this message translates to:
  /// **'Net Banking'**
  String get netBanking;

  /// No description provided for @cod.
  ///
  /// In en, this message translates to:
  /// **'COD'**
  String get cod;

  /// No description provided for @return_.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get return_;

  /// No description provided for @supply.
  ///
  /// In en, this message translates to:
  /// **'Supply'**
  String get supply;

  /// No description provided for @interState.
  ///
  /// In en, this message translates to:
  /// **'Inter-State'**
  String get interState;

  /// No description provided for @intraState.
  ///
  /// In en, this message translates to:
  /// **'Intra-State'**
  String get intraState;

  /// No description provided for @b2b.
  ///
  /// In en, this message translates to:
  /// **'B2B'**
  String get b2b;

  /// No description provided for @b2c.
  ///
  /// In en, this message translates to:
  /// **'B2C'**
  String get b2c;

  /// No description provided for @regular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get regular;

  /// No description provided for @composition.
  ///
  /// In en, this message translates to:
  /// **'Composition'**
  String get composition;

  /// No description provided for @unregistered.
  ///
  /// In en, this message translates to:
  /// **'Unregistered'**
  String get unregistered;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @taxable.
  ///
  /// In en, this message translates to:
  /// **'Taxable'**
  String get taxable;

  /// No description provided for @nonTaxable.
  ///
  /// In en, this message translates to:
  /// **'Non-Taxable'**
  String get nonTaxable;

  /// No description provided for @gst.
  ///
  /// In en, this message translates to:
  /// **'GST'**
  String get gst;

  /// No description provided for @cgst.
  ///
  /// In en, this message translates to:
  /// **'CGST'**
  String get cgst;

  /// No description provided for @sgst.
  ///
  /// In en, this message translates to:
  /// **'SGST'**
  String get sgst;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @inclusive.
  ///
  /// In en, this message translates to:
  /// **'Inclusive'**
  String get inclusive;

  /// No description provided for @exclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get exclusive;

  /// No description provided for @pdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdf;

  /// No description provided for @excel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get excel;

  /// No description provided for @csv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get csv;

  /// No description provided for @json.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get json;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get number;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get percentage;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @rupees.
  ///
  /// In en, this message translates to:
  /// **'Rupees'**
  String get rupees;

  /// No description provided for @inr.
  ///
  /// In en, this message translates to:
  /// **'INR'**
  String get inr;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloud;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @notSynced.
  ///
  /// In en, this message translates to:
  /// **'Not Synced'**
  String get notSynced;

  /// Title for the cloud sync status tile in Settings.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// Number of records waiting to be synced.
  ///
  /// In en, this message translates to:
  /// **'Pending records: {count}'**
  String pendingRecords(Object count);

  /// When the last successful sync occurred.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {when}'**
  String lastSynced(Object when);

  /// No description provided for @lastSyncedNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get lastSyncedNever;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineMode;

  /// No description provided for @onlineMode.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineMode;

  /// No description provided for @syncComplete.
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get syncComplete;

  /// Message shown when a manual sync fails.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {message}'**
  String syncFailed(Object message);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(Object count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String hoursAgo(Object count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(Object count);

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get noData;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get confirmDelete;

  /// No description provided for @editCompanyProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Company Profile'**
  String get editCompanyProfile;

  /// No description provided for @gstin.
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get gstin;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItemLabel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @scanLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanLabel;

  /// No description provided for @printLabel.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printLabel;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @adjustLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustLabel;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark Paid'**
  String get markPaid;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @billTo.
  ///
  /// In en, this message translates to:
  /// **'Bill To'**
  String get billTo;

  /// No description provided for @subTotal.
  ///
  /// In en, this message translates to:
  /// **'Sub Total'**
  String get subTotal;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @roundOff.
  ///
  /// In en, this message translates to:
  /// **'Round Off'**
  String get roundOff;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid'**
  String get amountPaid;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @invoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Invoice Date'**
  String get invoiceDate;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDateLabel;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get purchaseDate;

  /// No description provided for @quotationDate.
  ///
  /// In en, this message translates to:
  /// **'Quotation Date'**
  String get quotationDate;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @supplierGstinOptional.
  ///
  /// In en, this message translates to:
  /// **'Supplier GSTIN (Optional)'**
  String get supplierGstinOptional;

  /// No description provided for @vendorGstinOptional.
  ///
  /// In en, this message translates to:
  /// **'Vendor GSTIN (Optional)'**
  String get vendorGstinOptional;

  /// No description provided for @vendorNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Vendor Name (Optional)'**
  String get vendorNameOptional;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptional;

  /// No description provided for @gstAmount.
  ///
  /// In en, this message translates to:
  /// **'GST Amount'**
  String get gstAmount;

  /// No description provided for @taxAmount.
  ///
  /// In en, this message translates to:
  /// **'Tax Amount'**
  String get taxAmount;

  /// No description provided for @vendorTaxIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Vendor Tax ID (optional)'**
  String get vendorTaxIdOptional;

  /// No description provided for @optionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Optional notes'**
  String get optionalNotes;

  /// No description provided for @optionalNotesCustomer.
  ///
  /// In en, this message translates to:
  /// **'Optional notes for customer'**
  String get optionalNotesCustomer;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount Amount ({currencySymbol})'**
  String discountAmount(String currencySymbol);

  /// No description provided for @discountPercentage.
  ///
  /// In en, this message translates to:
  /// **'Discount Percentage'**
  String get discountPercentage;

  /// No description provided for @rupeesLabel.
  ///
  /// In en, this message translates to:
  /// **'{currencySymbol}'**
  String rupeesLabel(String currencySymbol);

  /// No description provided for @fastMoving.
  ///
  /// In en, this message translates to:
  /// **'Fast Moving'**
  String get fastMoving;

  /// No description provided for @slowMoving.
  ///
  /// In en, this message translates to:
  /// **'Slow Moving'**
  String get slowMoving;

  /// No description provided for @deadStock.
  ///
  /// In en, this message translates to:
  /// **'Dead Stock'**
  String get deadStock;

  /// No description provided for @byRevenue.
  ///
  /// In en, this message translates to:
  /// **'By Revenue'**
  String get byRevenue;

  /// No description provided for @byQuantity.
  ///
  /// In en, this message translates to:
  /// **'By Quantity'**
  String get byQuantity;

  /// No description provided for @notSold.
  ///
  /// In en, this message translates to:
  /// **'Not Sold'**
  String get notSold;

  /// No description provided for @gstSummaryReport.
  ///
  /// In en, this message translates to:
  /// **'GST Summary Report'**
  String get gstSummaryReport;

  /// No description provided for @vatSummaryReport.
  ///
  /// In en, this message translates to:
  /// **'VAT Summary Report'**
  String get vatSummaryReport;

  /// No description provided for @assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets;

  /// No description provided for @liabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get liabilities;

  /// No description provided for @ownersEquity.
  ///
  /// In en, this message translates to:
  /// **'Owner\'s Equity'**
  String get ownersEquity;

  /// No description provided for @deleteInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Invoice?'**
  String get deleteInvoiceTitle;

  /// No description provided for @deletePurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Purchase?'**
  String get deletePurchaseTitle;

  /// No description provided for @duplicateInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Invoice?'**
  String get duplicateInvoiceTitle;

  /// No description provided for @restoreFromCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from Cloud?'**
  String get restoreFromCloudTitle;

  /// No description provided for @clearAllDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data?'**
  String get clearAllDataTitle;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @setPinShort.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPinShort;

  /// No description provided for @shareInvoice.
  ///
  /// In en, this message translates to:
  /// **'Share Invoice'**
  String get shareInvoice;

  /// No description provided for @shareAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get shareAsPdf;

  /// No description provided for @printQuotation.
  ///
  /// In en, this message translates to:
  /// **'Print Quotation'**
  String get printQuotation;

  /// No description provided for @thermalPrinterSize.
  ///
  /// In en, this message translates to:
  /// **'Thermal Printer (58mm/80mm)'**
  String get thermalPrinterSize;

  /// No description provided for @paperSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Paper Size:'**
  String get paperSizeLabel;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importBackup;

  /// No description provided for @exportImportData.
  ///
  /// In en, this message translates to:
  /// **'Export/Import your data'**
  String get exportImportData;

  /// No description provided for @backupToCloud.
  ///
  /// In en, this message translates to:
  /// **'Backup to Cloud'**
  String get backupToCloud;

  /// No description provided for @transportDetails.
  ///
  /// In en, this message translates to:
  /// **'Transport Details'**
  String get transportDetails;

  /// No description provided for @transportMode.
  ///
  /// In en, this message translates to:
  /// **'Transport Mode'**
  String get transportMode;

  /// No description provided for @vehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get vehicleNumber;

  /// No description provided for @ewayBillEinvoice.
  ///
  /// In en, this message translates to:
  /// **'E-Way Bill / E-Invoice'**
  String get ewayBillEinvoice;

  /// No description provided for @approxDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'Approx Distance (km)'**
  String get approxDistanceKm;

  /// No description provided for @ewayBillNumberIfGenerated.
  ///
  /// In en, this message translates to:
  /// **'E-Way Bill Number (if already generated)'**
  String get ewayBillNumberIfGenerated;

  /// No description provided for @allDataCleared.
  ///
  /// In en, this message translates to:
  /// **'All data cleared'**
  String get allDataCleared;

  /// No description provided for @createQuotationForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Create a quotation for your customer'**
  String get createQuotationForCustomer;

  /// No description provided for @createDeliveryNotes.
  ///
  /// In en, this message translates to:
  /// **'Create delivery notes for goods'**
  String get createDeliveryNotes;

  /// No description provided for @addNewProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Add New Product'**
  String get addNewProductLabel;

  /// No description provided for @tapNewProductToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New Product\" to add one'**
  String get tapNewProductToAdd;

  /// No description provided for @scanNew.
  ///
  /// In en, this message translates to:
  /// **'Scan New'**
  String get scanNew;

  /// No description provided for @scanSupplierBill.
  ///
  /// In en, this message translates to:
  /// **'Scan a Supplier Bill'**
  String get scanSupplierBill;

  /// No description provided for @recognizedText.
  ///
  /// In en, this message translates to:
  /// **'Recognized Text'**
  String get recognizedText;

  /// No description provided for @positionBillFrame.
  ///
  /// In en, this message translates to:
  /// **'Position the bill within the frame. The app will auto-detect edges and extract vendor, amount, and date.'**
  String get positionBillFrame;

  /// No description provided for @driverName.
  ///
  /// In en, this message translates to:
  /// **'Driver Name'**
  String get driverName;

  /// No description provided for @recreateReminders.
  ///
  /// In en, this message translates to:
  /// **'Re-create reminders for unpaid invoices'**
  String get recreateReminders;

  /// No description provided for @convertToInvoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Convert to Invoice: Go to Create Invoice and select same customer'**
  String get convertToInvoiceHint;

  /// No description provided for @noteGstJsonUpload.
  ///
  /// In en, this message translates to:
  /// **'Note: This app generates the JSON format required by the GST portal. You need to upload this JSON to the official GST website to get the actual E-Way Bill or E-Invoice with IRN and QR code.'**
  String get noteGstJsonUpload;

  /// No description provided for @minAmount.
  ///
  /// In en, this message translates to:
  /// **'Min {currencySymbol}'**
  String minAmount(String currencySymbol);

  /// No description provided for @maxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max {currencySymbol}'**
  String maxAmount(String currencySymbol);

  /// No description provided for @egDamagedFoundExtra.
  ///
  /// In en, this message translates to:
  /// **'e.g. Damaged, Found extra, Theft'**
  String get egDamagedFoundExtra;

  /// No description provided for @egTermsExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Goods once sold will not be returned.'**
  String get egTermsExample;

  /// No description provided for @quoteBadge.
  ///
  /// In en, this message translates to:
  /// **'QUOTE'**
  String get quoteBadge;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomer;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @noMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No items match filters'**
  String get noMatchFilters;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @totalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Collected'**
  String get totalCollected;

  /// No description provided for @totalReceivable.
  ///
  /// In en, this message translates to:
  /// **'Total Receivable'**
  String get totalReceivable;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get totalCustomers;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get totalProducts;

  /// No description provided for @unpaidInvoices.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Invoices'**
  String get unpaidInvoices;

  /// No description provided for @overdueInvoices.
  ///
  /// In en, this message translates to:
  /// **'Overdue Invoices'**
  String get overdueInvoices;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paymentReceived;

  /// No description provided for @vendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get vendor;

  /// No description provided for @notDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get notDetected;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get notConnected;

  /// No description provided for @scanDevices.
  ///
  /// In en, this message translates to:
  /// **'Scan Devices'**
  String get scanDevices;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @salesInvoices.
  ///
  /// In en, this message translates to:
  /// **'Sales Invoices'**
  String get salesInvoices;

  /// No description provided for @purchaseBills.
  ///
  /// In en, this message translates to:
  /// **'Purchase Bills'**
  String get purchaseBills;

  /// No description provided for @netGstPayable.
  ///
  /// In en, this message translates to:
  /// **'Net GST Payable'**
  String get netGstPayable;

  /// No description provided for @salesOverview.
  ///
  /// In en, this message translates to:
  /// **'Sales Overview'**
  String get salesOverview;

  /// No description provided for @paymentStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatusTitle;

  /// No description provided for @verifyingPayment.
  ///
  /// In en, this message translates to:
  /// **'Verifying Payment'**
  String get verifyingPayment;

  /// No description provided for @verifyPayment.
  ///
  /// In en, this message translates to:
  /// **'Verify Payment'**
  String get verifyPayment;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful'**
  String get paymentSuccessful;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get paymentFailed;

  /// No description provided for @paymentFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your payment. You can retry or go back.'**
  String get paymentFailedSubtitle;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment Cancelled'**
  String get paymentCancelled;

  /// No description provided for @paymentCancelledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You cancelled the payment. Try again when you\'re ready.'**
  String get paymentCancelledSubtitle;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment Pending'**
  String get paymentPending;

  /// No description provided for @paymentPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still being processed. Retry in a moment.'**
  String get paymentPendingSubtitle;

  /// No description provided for @paymentErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while checking your payment.'**
  String get paymentErrorSubtitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @financialSummary.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary'**
  String get financialSummary;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @stockInventory.
  ///
  /// In en, this message translates to:
  /// **'Stock / Inventory'**
  String get stockInventory;

  /// No description provided for @accountsReceivable.
  ///
  /// In en, this message translates to:
  /// **'Accounts Receivable'**
  String get accountsReceivable;

  /// No description provided for @cashAndBank.
  ///
  /// In en, this message translates to:
  /// **'Cash & Bank'**
  String get cashAndBank;

  /// No description provided for @accountsPayable.
  ///
  /// In en, this message translates to:
  /// **'Accounts Payable'**
  String get accountsPayable;

  /// No description provided for @businessInProfit.
  ///
  /// In en, this message translates to:
  /// **'Business is in profit'**
  String get businessInProfit;

  /// No description provided for @businessInLoss.
  ///
  /// In en, this message translates to:
  /// **'Business is in loss'**
  String get businessInLoss;

  /// No description provided for @outputGstSales.
  ///
  /// In en, this message translates to:
  /// **'Output GST (Sales)'**
  String get outputGstSales;

  /// No description provided for @inputGstPurchases.
  ///
  /// In en, this message translates to:
  /// **'Input GST (Purchases)'**
  String get inputGstPurchases;

  /// No description provided for @taxableValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Taxable Value'**
  String get taxableValueLabel;

  /// No description provided for @netOutputGst.
  ///
  /// In en, this message translates to:
  /// **'Net Output GST'**
  String get netOutputGst;

  /// No description provided for @netInputGst.
  ///
  /// In en, this message translates to:
  /// **'Net Input GST'**
  String get netInputGst;

  /// No description provided for @creditNoteGstLine.
  ///
  /// In en, this message translates to:
  /// **'(-) Credit Note GST'**
  String get creditNoteGstLine;

  /// No description provided for @debitNoteGstLine.
  ///
  /// In en, this message translates to:
  /// **'(-) Debit Note GST'**
  String get debitNoteGstLine;

  /// No description provided for @allTimeSummary.
  ///
  /// In en, this message translates to:
  /// **'All-Time Summary'**
  String get allTimeSummary;

  /// No description provided for @totalOutputGst.
  ///
  /// In en, this message translates to:
  /// **'Total Output GST'**
  String get totalOutputGst;

  /// No description provided for @totalInputGst.
  ///
  /// In en, this message translates to:
  /// **'Total Input GST'**
  String get totalInputGst;

  /// No description provided for @netGstTillDate.
  ///
  /// In en, this message translates to:
  /// **'Net GST Till Date'**
  String get netGstTillDate;

  /// No description provided for @gstPayableLabel.
  ///
  /// In en, this message translates to:
  /// **'GST Payable'**
  String get gstPayableLabel;

  /// No description provided for @gstRefund.
  ///
  /// In en, this message translates to:
  /// **'GST Refund'**
  String get gstRefund;

  /// No description provided for @outputTaxableValue.
  ///
  /// In en, this message translates to:
  /// **'Output Taxable Value'**
  String get outputTaxableValue;

  /// No description provided for @outputCgstSgst.
  ///
  /// In en, this message translates to:
  /// **'Output CGST + SGST'**
  String get outputCgstSgst;

  /// No description provided for @inputTaxableValue.
  ///
  /// In en, this message translates to:
  /// **'Input Taxable Value'**
  String get inputTaxableValue;

  /// No description provided for @inputCgstSgst.
  ///
  /// In en, this message translates to:
  /// **'Input CGST + SGST'**
  String get inputCgstSgst;

  /// No description provided for @thirtyDaysTotal.
  ///
  /// In en, this message translates to:
  /// **'30 Days Total'**
  String get thirtyDaysTotal;

  /// No description provided for @avgDaily.
  ///
  /// In en, this message translates to:
  /// **'Avg Daily'**
  String get avgDaily;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best Day'**
  String get bestDay;

  /// No description provided for @noSalesLast30Days.
  ///
  /// In en, this message translates to:
  /// **'No sales data for last 30 days'**
  String get noSalesLast30Days;

  /// No description provided for @twelveMonthProfit.
  ///
  /// In en, this message translates to:
  /// **'12-Month Profit'**
  String get twelveMonthProfit;

  /// No description provided for @profitableMonths.
  ///
  /// In en, this message translates to:
  /// **'Profitable Months'**
  String get profitableMonths;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @qtySold.
  ///
  /// In en, this message translates to:
  /// **'Qty Sold'**
  String get qtySold;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @atCost.
  ///
  /// In en, this message translates to:
  /// **'At Cost'**
  String get atCost;

  /// No description provided for @atSalePrice.
  ///
  /// In en, this message translates to:
  /// **'At Sale Price'**
  String get atSalePrice;

  /// No description provided for @monthlySalesTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly Sales Trend'**
  String get monthlySalesTrend;

  /// No description provided for @noInvoiceDataChart.
  ///
  /// In en, this message translates to:
  /// **'No invoice data for chart'**
  String get noInvoiceDataChart;

  /// No description provided for @noMonthlyData.
  ///
  /// In en, this message translates to:
  /// **'No monthly data available'**
  String get noMonthlyData;

  /// No description provided for @payable.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get payable;

  /// No description provided for @noLowStockItems.
  ///
  /// In en, this message translates to:
  /// **'No low stock items'**
  String get noLowStockItems;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock'**
  String get currentStock;

  /// No description provided for @invoicePrinted.
  ///
  /// In en, this message translates to:
  /// **'Invoice printed'**
  String get invoicePrinted;

  /// No description provided for @testPagePrinted.
  ///
  /// In en, this message translates to:
  /// **'Test page printed'**
  String get testPagePrinted;

  /// No description provided for @printFailed.
  ///
  /// In en, this message translates to:
  /// **'Print failed'**
  String get printFailed;

  /// No description provided for @failedToConnect.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect'**
  String get failedToConnect;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent'**
  String get passwordResetSent;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @minSixChars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get minSixChars;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @itemDescription.
  ///
  /// In en, this message translates to:
  /// **'Item Description'**
  String get itemDescription;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice No'**
  String get invoiceNo;

  /// No description provided for @scanToPayUpi.
  ///
  /// In en, this message translates to:
  /// **'Scan to Pay via UPI'**
  String get scanToPayUpi;

  /// No description provided for @thankYouBusiness.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business!'**
  String get thankYouBusiness;

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotalLabel;

  /// No description provided for @billLanguage.
  ///
  /// In en, this message translates to:
  /// **'Bill Language'**
  String get billLanguage;

  /// No description provided for @applyAppLanguageToBills.
  ///
  /// In en, this message translates to:
  /// **'Print bills in app language'**
  String get applyAppLanguageToBills;

  /// No description provided for @billLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When off, invoices & receipts stay in English'**
  String get billLanguageSubtitle;

  /// No description provided for @dashboardOptions.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Options'**
  String get dashboardOptions;

  /// No description provided for @dashboardOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what to show on dashboard'**
  String get dashboardOptionsSubtitle;

  /// No description provided for @basicOptionsLocked.
  ///
  /// In en, this message translates to:
  /// **'Basic options always stay on'**
  String get basicOptionsLocked;

  /// No description provided for @purchasesSummary.
  ///
  /// In en, this message translates to:
  /// **'Purchases Summary'**
  String get purchasesSummary;

  /// No description provided for @expensesSummary.
  ///
  /// In en, this message translates to:
  /// **'Expenses Summary'**
  String get expensesSummary;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptionPlans.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plans'**
  String get subscriptionPlans;

  /// No description provided for @chooseAPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get chooseAPlan;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get currentPlan;

  /// No description provided for @noActivePlan.
  ///
  /// In en, this message translates to:
  /// **'No active plan'**
  String get noActivePlan;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires on {date}'**
  String expiresOn(Object date);

  /// No description provided for @selectDuration.
  ///
  /// In en, this message translates to:
  /// **'Select Duration'**
  String get selectDuration;

  /// No description provided for @chooseYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get chooseYourPlan;

  /// No description provided for @everythingInBasic.
  ///
  /// In en, this message translates to:
  /// **'Everything in Basic'**
  String get everythingInBasic;

  /// No description provided for @everythingInStandard.
  ///
  /// In en, this message translates to:
  /// **'Everything in Standard'**
  String get everythingInStandard;

  /// No description provided for @planActivated.
  ///
  /// In en, this message translates to:
  /// **'{tier} plan activated'**
  String planActivated(Object tier);

  /// No description provided for @activeSince.
  ///
  /// In en, this message translates to:
  /// **'Active since {date}'**
  String activeSince(Object date);

  /// No description provided for @trialPlan.
  ///
  /// In en, this message translates to:
  /// **'Trial Plan'**
  String get trialPlan;

  /// No description provided for @trialPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All Premium features for 1 week at just {currencySymbol}1'**
  String trialPlanSubtitle(String currencySymbol);

  /// No description provided for @startTrial.
  ///
  /// In en, this message translates to:
  /// **'Start Trial'**
  String get startTrial;

  /// No description provided for @trialAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'You have already used your free trial.'**
  String get trialAlreadyUsed;

  /// No description provided for @trialUsed.
  ///
  /// In en, this message translates to:
  /// **'Trial Used'**
  String get trialUsed;

  /// No description provided for @approxPerMonth.
  ///
  /// In en, this message translates to:
  /// **'≈ {price}/month'**
  String approxPerMonth(Object price);

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Plan'**
  String get choosePlan;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @unlockAllFeatures.
  ///
  /// In en, this message translates to:
  /// **'Unlock all features'**
  String get unlockAllFeatures;

  /// No description provided for @upgradePlan.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get upgradePlan;

  /// No description provided for @basicPlanLimitedFeatures.
  ///
  /// In en, this message translates to:
  /// **'Basic plan has limited features'**
  String get basicPlanLimitedFeatures;

  /// No description provided for @upgradeToPremiumForAllFeatures.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium for all features'**
  String get upgradeToPremiumForAllFeatures;

  /// No description provided for @featureLocked.
  ///
  /// In en, this message translates to:
  /// **'Feature locked'**
  String get featureLocked;

  /// No description provided for @featureLockedDescription.
  ///
  /// In en, this message translates to:
  /// **'This feature is not available in your current plan. Upgrade to unlock it.'**
  String get featureLockedDescription;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
  String get viewPlans;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @signInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully'**
  String get signInSuccess;

  /// No description provided for @signOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully'**
  String get signOutSuccess;

  /// No description provided for @setupCompany.
  ///
  /// In en, this message translates to:
  /// **'Setup Company'**
  String get setupCompany;

  /// No description provided for @setupCompanySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your business profile'**
  String get setupCompanySubtitle;

  /// No description provided for @addLogo.
  ///
  /// In en, this message translates to:
  /// **'Add Logo'**
  String get addLogo;

  /// No description provided for @changeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change Logo'**
  String get changeLogo;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and Continue'**
  String get saveAndContinue;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @iAgreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the {terms} and {privacy}'**
  String iAgreeToTerms(Object privacy, Object terms);

  /// No description provided for @iAgreeToThe.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get iAgreeToThe;

  /// No description provided for @pleaseAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms and conditions to continue'**
  String get pleaseAcceptTerms;

  /// No description provided for @networkPrinter.
  ///
  /// In en, this message translates to:
  /// **'Network Printer'**
  String get networkPrinter;

  /// No description provided for @printerHost.
  ///
  /// In en, this message translates to:
  /// **'Printer IP / Hostname'**
  String get printerHost;

  /// No description provided for @printerPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get printerPort;

  /// No description provided for @printerLabel.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get printerLabel;

  /// No description provided for @desktopPrinterHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop Thermal Printing'**
  String get desktopPrinterHelpTitle;

  /// No description provided for @desktopPrinterHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Most desktop receipt printers (Epson, Star, generic 58/80mm) accept ESC/POS over raw TCP. Enter the printer\'s IP address — the default port is 9100. Make sure the printer is on the same network as this computer.'**
  String get desktopPrinterHelpBody;

  /// No description provided for @barcodeScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get barcodeScannerTitle;

  /// No description provided for @barcodeScannerUsbHint.
  ///
  /// In en, this message translates to:
  /// **'Plug a USB barcode scanner into your computer, then click in the field below and scan. The value will be detected automatically.'**
  String get barcodeScannerUsbHint;

  /// No description provided for @barcodeScannerFocusField.
  ///
  /// In en, this message translates to:
  /// **'Scan here'**
  String get barcodeScannerFocusField;

  /// No description provided for @barcodeScannerManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Type the barcode and press Enter.'**
  String get barcodeScannerManualEntry;

  /// No description provided for @barcodeScannerUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Camera scanning is not available on this platform. Use a USB scanner or type the code manually.'**
  String get barcodeScannerUnsupported;

  /// No description provided for @barcodeDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected: {code}'**
  String barcodeDetected(Object code);

  /// No description provided for @ocrUnsupportedOnPlatform.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR is not available on this platform. Use a mobile device to scan receipts with the camera, or enter the details manually.'**
  String get ocrUnsupportedOnPlatform;

  /// No description provided for @ocrInitializeFailed.
  ///
  /// In en, this message translates to:
  /// **'OCR engine failed to start: {error}'**
  String ocrInitializeFailed(Object error);

  /// No description provided for @ocrDesktopHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanning'**
  String get ocrDesktopHelpTitle;

  /// No description provided for @ocrDesktopHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo of the receipt — the on-device OCR engine extracts the text and matches it to the purchase fields. Use the crop tool to focus on a single line for higher accuracy.'**
  String get ocrDesktopHelpBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'pa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'pa':
      return AppLocalizationsPa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
