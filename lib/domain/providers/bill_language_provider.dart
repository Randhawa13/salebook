import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../generated/app_localizations.dart';
import 'locale_provider.dart';

/// Whether printed bills / PDFs / receipts should follow the app language.
/// When false (default), bills stay in English regardless of the app language.
final billLanguageProvider =
    StateNotifierProvider<BillLanguageNotifier, bool>((ref) {
  return BillLanguageNotifier();
});

class BillLanguageNotifier extends StateNotifier<bool> {
  static const _key = 'apply_app_language_to_bills';

  BillLanguageNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

/// Resolves the [AppLocalizations] to use for printed bills / PDFs / receipts.
///
/// If the "print bills in app language" toggle is on, the current app locale is
/// used; otherwise English is used. Works without a [BuildContext] because the
/// PDF/print generators run outside the widget tree.
AppLocalizations billLocalizations(WidgetRef ref) {
  final applyAppLanguage = ref.read(billLanguageProvider);
  final locale = applyAppLanguage ? ref.read(localeProvider) : const Locale('en');
  return lookupAppLocalizations(locale);
}
