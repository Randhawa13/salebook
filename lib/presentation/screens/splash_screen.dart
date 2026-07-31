import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_colors.dart';
import '../../generated/app_localizations.dart';
import '../../data/local/database_service.dart';
import '../../domain/services/notification_service.dart';
import '../../domain/services/reminder_service.dart';
import '../../domain/services/exchange_rate_service.dart';
import '../../domain/services/auth_service.dart';
import '../../domain/providers/company_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../routes/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _hasError = false;
  String _errorMessage = '';
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
    // Defer initialization until after the first frame is rendered so the
    // splash screen appears immediately and the user sees a fast launch.
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    // Initialize notifications in the background; don't block the app launch
    // if the notification plugin takes time or fails.
    unawaited(LocalNotificationService().init());

    try {
      // Check the cached auth state while the logo animates.
      final isSignedIn = await AuthService.instance.isSignedIn();
      if (!mounted) return;

      if (!isSignedIn) {
        // Signed-out users don't need the local database to show the login
        // screen. Skip DB initialization here so the app launches as fast as
        // possible; the database will initialize when the user signs in.
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRouter.login);
        return;
      }

      // Signed-in users need the database ready before we can read the company.
      await DatabaseService().init();
      if (!mounted) return;

      // Warm up exchange rates (live if online, cached/default otherwise) so
      // a later country/currency switch uses fresh figures.
      unawaited(ExchangeRateService.instance.ensureRatesLoaded());

      // Reschedule invoice reminders and surface overdue / low-stock alerts
      // on launch. Runs in the background so it never delays navigation.
      unawaited(ReminderService().runStartupChecks());

      ref.read(companyProvider.notifier).loadCompany();
      final company = ref.read(companyProvider);
      if (!mounted) return;

      if (company == null) {
        Navigator.pushReplacementNamed(context, AppRouter.setupCompany);
      } else {
        Navigator.pushReplacementNamed(context, AppRouter.dashboard);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to initialize app: $e';
        });
      }
    }
  }

  Future<void> _retry() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    await _initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    size: 56,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.appName,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tagline,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 48),
                if (_hasError)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium!.copyWith(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
