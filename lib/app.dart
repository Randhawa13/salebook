import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'generated/app_localizations.dart';
import 'core/constants/app_theme.dart';
import 'domain/providers/theme_provider.dart';
import 'domain/providers/locale_provider.dart';
import 'presentation/widgets/backup_scheduler.dart';
import 'routes/app_router.dart';

class SaleBookApp extends StatelessWidget {
  const SaleBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(child: _ThemedApp());
  }
}

class _ThemedApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'SaleBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('hi'), Locale('pa')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) {
        // Ensure the navigator uses the correct theme transitions.
        return BackupScheduler(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
