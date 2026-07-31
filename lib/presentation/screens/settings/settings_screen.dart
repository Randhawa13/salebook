import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/country/country_config.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/country_flag.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../data/local/database_service.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/invoice_style.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../../domain/providers/credit_note_provider.dart';
import '../../../domain/providers/debit_note_provider.dart';
import '../../../domain/providers/stock_adjustment_provider.dart';
import '../../../domain/providers/delivery_challan_provider.dart';
import '../../../domain/services/json_backup_service.dart';
import '../../../domain/services/cloud_backup_service.dart';
import '../../../domain/providers/offline_sync_provider.dart';
import '../../../domain/services/notification_service.dart';
import '../../../domain/services/reminder_service.dart';
import '../../../domain/services/currency_migration_service.dart';
import '../../../core/utils/currency_converter.dart';
import '../../../domain/services/exchange_rate_service.dart';
import '../../../domain/services/pin_service.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../domain/providers/locale_provider.dart';
import '../../../domain/providers/bill_language_provider.dart';
import '../../../core/utils/subscription_feature_map.dart';
import '../../../domain/providers/dashboard_options_provider.dart';
import '../../../domain/providers/subscription_provider.dart';
import '../../../routes/app_router.dart';
import '../../widgets/feature_guard.dart';
import '../../../generated/app_localizations.dart';
import '../../widgets/pin_dialog.dart';
import '../customers/customer_list_screen.dart';
import '../products/product_list_screen.dart';
import '../reports/audit_log_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          // Signed-in account card
          Consumer(
            builder: (context, ref, child) {
              final user = ref.watch(authProvider);
              if (user == null) return const SizedBox.shrink();
              return Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.secondaryContainer,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .onSecondaryContainer
                            .withValues(alpha: 0.15),
                        backgroundImage: user.photoUrl != null
                            ? NetworkImage(user.photoUrl!)
                            : null,
                        child: user.photoUrl == null
                            ? Icon(
                                Icons.account_circle,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName ?? l10n.user,
                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                                  ),
                            ),
                            if (user.email != null)
                              Text(
                                user.email!,
                                style: Theme.of(context).textTheme.bodySmall!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondaryContainer
                                          .withValues(alpha: 0.8),
                                    ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await ref.read(authProvider.notifier).signOut();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.signOutSuccess,
                                ),
                              ),
                            );
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRouter.login,
                              (route) => false,
                            );
                          }
                        },
                        icon: Icon(
                          Icons.logout_rounded,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                        tooltip: l10n.signOut,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Company Profile Card
          if (company != null)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.primaryContainer,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Icon(
                            Icons.business_rounded,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                company.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                              ),
                              Builder(
                                builder: (context) {
                                  final taxLabel = CountryRegistry.getConfig(
                                    company.countryCode,
                                  ).taxRegistrationLabel;
                                  final taxNumber = company.countryCode == 'IN'
                                      ? company.gstin
                                      : company.taxRegistrationNumber;
                                  if (taxNumber == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Text(
                                    '$taxLabel: $taxNumber',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer
                                              .withValues(alpha: 0.8),
                                        ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (company.phone != null || company.email != null) ...[
                      const SizedBox(height: 16),
                      Divider(
                        color: Theme.of(
                          context,
                        ).colorScheme.onPrimaryContainer.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 8),
                      if (company.phone != null)
                        _buildCompanyInfoRow(
                          context,
                          Icons.phone_rounded,
                          company.phone!,
                        ),
                      if (company.email != null)
                        _buildCompanyInfoRow(
                          context,
                          Icons.email_rounded,
                          company.email!,
                        ),
                      if (company.address != null)
                        _buildCompanyInfoRow(
                          context,
                          Icons.location_on_rounded,
                          company.address!,
                        ),
                    ],
                  ],
                ),
              ),
            ),

          _SectionTitle(l10n.business),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(
              Icons.business_rounded,
              color: AppColors.primary,
            ),
            title: Text(l10n.companyProfile),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showEditCompanyDialog(context, ref, company),
          ),
          ListTile(
            leading: const Icon(
              Icons.public_rounded,
              color: AppColors.info,
            ),
            title: Text(l10n.country),
            subtitle: Text(
              company != null
                  ? CountryRegistry.getConfig(company.countryCode).name
                  : l10n.selectCountry,
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showCountryPicker(context, ref, company),
          ),
          ListTile(
            leading: const Icon(
              Icons.people_rounded,
              color: AppColors.secondary,
            ),
            title: Text(l10n.customers),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomerListScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2, color: Colors.teal),
            title: Text(l10n.products),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProductListScreen()),
            ),
          ),

          // Appearance
            ],
          ),
          _ExchangeRateTile(company: company),
          _SectionTitle(l10n.appearance),
          _SettingsGroup(
            children: [
          Consumer(
            builder: (context, ref, child) {
              final themeMode = ref.watch(themeProvider);
              final isDark = themeMode == ThemeMode.dark;
              final l10n = AppLocalizations.of(context)!;
              return ListTile(
                leading: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: isDark ? Colors.purple : AppColors.warning,
                ),
                title: Text(l10n.darkMode),
                subtitle: Text(isDark ? l10n.enabled : l10n.disabled),
                trailing: Switch(
                  value: isDark,
                  onChanged: (_) =>
                      ref.read(themeProvider.notifier).toggleTheme(),
                ),
              );
            },
          ),
          Consumer(
            builder: (context, ref, child) {
              final locale = ref.watch(localeProvider);
              final l10n = AppLocalizations.of(context)!;
              String languageName;
              switch (locale.languageCode) {
                case 'hi':
                  languageName = l10n.hindi;
                  break;
                case 'pa':
                  languageName = l10n.punjabi;
                  break;
                default:
                  languageName = l10n.english;
              }
              return ListTile(
                leading: const Icon(
                  Icons.language_rounded,
                  color: AppColors.info,
                ),
                title: Text(l10n.language),
                subtitle: Text(languageName),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => _showLanguagePicker(context, ref),
              );
            },
          ),

          // Bill Language toggle
          Consumer(
            builder: (context, ref, child) {
              final applyToBills = ref.watch(billLanguageProvider);
              final l10n = AppLocalizations.of(context)!;
              return SwitchListTile(
                secondary: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.info,
                ),
                title: Text(l10n.applyAppLanguageToBills),
                subtitle: Text(l10n.billLanguageSubtitle),
                value: applyToBills,
                onChanged: (_) =>
                    ref.read(billLanguageProvider.notifier).toggle(),
              );
            },
          ),

            ],
          ),
          _SectionTitle(l10n.subscription),
          _SettingsGroup(
            children: [
          Consumer(
            builder: (context, ref, child) {
              final subscription = ref.watch(subscriptionProvider);
              return ListTile(
                leading: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.warning,
                ),
                title: Text(l10n.subscriptionPlans),
                subtitle: Text(
                  subscription.isActive
                      ? '${subscription.tier.name} • ${subscription.duration.label}'
                      : l10n.chooseAPlan,
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => Navigator.pushNamed(context, AppRouter.buyPlan),
              );
            },
          ),

            ],
          ),
          _SectionTitle(l10n.dashboardOptions),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(
              Icons.dashboard_customize_rounded,
              color: AppColors.primary,
            ),
            title: Text(l10n.dashboardOptions),
            subtitle: Text(l10n.dashboardOptionsSubtitle),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showDashboardOptionsDialog(context, ref),
          ),

            ],
          ),
          _SectionTitle(l10n.invoiceShort),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.primary,
            ),
            title: Text(l10n.invoiceStyle),
            subtitle: Text(company?.invoiceStyle?.displayName ?? 'Classic'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showInvoiceStylePicker(context, ref, company),
          ),

            ],
          ),
          _SectionTitle(l10n.notifications),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(
              Icons.notifications_active_rounded,
              color: AppColors.secondary,
            ),
            title: Text(l10n.checkDuePayments),
            subtitle: Text(l10n.notifyOverdueNow),
            onTap: () async {
              final service = LocalNotificationService();
              final granted = await service.requestPermission();
              if (!granted) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.notificationPermissionDenied)),
                  );
                }
                return;
              }
              await ReminderService().checkAndNotifyOverdue();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.duePaymentNotificationsSent)),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule_rounded, color: AppColors.info),
            title: Text(l10n.paymentReminders),
            subtitle: Text(l10n.autoRemindDue),
            trailing: StatefulBuilder(
              builder: (context, setState) => FutureBuilder<bool>(
                future: _getRemindersEnabled(),
                builder: (context, snapshot) {
                  final enabled = snapshot.data ?? false;
                  return Switch(
                    value: enabled,
                    onChanged: (v) async {
                      await _setRemindersEnabled(v);
                      if (v) {
                        await ReminderService().rescheduleAllReminders();
                      } else {
                        await LocalNotificationService().cancelAll();
                      }
                      setState(() {});
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              v
                                  ? l10n.remindersEnabled
                                  : l10n.remindersDisabled,
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.event_repeat_rounded,
              color: AppColors.accent,
            ),
            title: const Text('Reminder Frequency'),
            subtitle: const Text('Repeat unpaid-payment reminders'),
            trailing: StatefulBuilder(
              builder: (context, setState) => FutureBuilder<int>(
                future: ReminderService().getReminderDays(),
                builder: (context, snapshot) {
                  final days = snapshot.data ?? 0;
                  return TextButton(
                    onPressed: () async {
                      final selected =
                          await _showReminderDaysPicker(context, days);
                      if (selected != null) {
                        await ReminderService().setReminderDays(selected);
                        setState(() {});
                      }
                    },
                    child: Text(_reminderDaysLabel(days)),
                  );
                },
              ),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.refresh_rounded,
              color: AppColors.warning,
            ),
            title: Text(l10n.rescheduleAllReminders),
            subtitle: Text(l10n.recreateReminders),
            onTap: () async {
              await ReminderService().rescheduleAllReminders();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.allRemindersRescheduled)),
                );
              }
            },
          ),

            ],
          ),
          _SectionTitle(l10n.security),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(Icons.lock_rounded, color: AppColors.danger),
            title: Text(l10n.pinProtection),
            subtitle: Text(l10n.requirePinForDeletions),
            trailing: FutureBuilder<bool>(
              future: PinService().isPinEnabled(),
              builder: (context, snapshot) {
                final enabled = snapshot.data ?? false;
                return Switch(
                  value: enabled,
                  onChanged: (v) async {
                    if (v) {
                      _showSetPinDialog(context);
                    } else {
                      final verified = await PinDialog.verify(
                        context,
                        subtitle: l10n.confirmPin,
                      );
                      if (verified) {
                        await PinService().clearPin();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.pinProtectionDisabled)),
                          );
                        }
                      }
                    }
                  },
                );
              },
            ),
          ),
          FeatureGuardListTile(
            feature: SubscriptionFeature.auditLog,
            leading: const Icon(
              Icons.verified_user_rounded,
              color: AppColors.success,
            ),
            title: Text(l10n.auditLog),
            subtitle: Text(l10n.viewAllChanges),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuditLogScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.shield_rounded, color: AppColors.warning),
            title: Text(l10n.tamperCheck),
            subtitle: Text(l10n.verifyInvoiceIntegrity),
            onTap: () => _runTamperCheck(context, ref),
          ),

            ],
          ),
          _SectionTitle(l10n.data),
          _SettingsGroup(
            children: [
          FeatureGuardListTile(
            feature: SubscriptionFeature.backupRestore,
            leading: const Icon(Icons.backup_rounded, color: AppColors.info),
            title: Text(l10n.backupRestore),
            subtitle: Text(l10n.exportImportData),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showBackupOptions(context, ref),
          ),
          Consumer(
            builder: (context, ref, child) {
              final syncState = ref.watch(offlineSyncProvider);
              final l10n = AppLocalizations.of(context)!;
              final theme = Theme.of(context);

              final Color statusColor = syncState.isOnline
                  ? AppColors.success
                  : AppColors.danger;
              final IconData statusIcon = syncState.isOnline
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_off_rounded;

              String subtitle;
              if (syncState.isSyncing) {
                subtitle = l10n.syncing;
              } else if (syncState.lastSyncAt != null) {
                subtitle = l10n.lastSynced(
                  _formatLastSync(syncState.lastSyncAt!, l10n),
                );
              } else {
                subtitle = l10n.lastSynced(l10n.lastSyncedNever);
              }

              if (syncState.pendingCount > 0 && !syncState.isSyncing) {
                subtitle += ' • ${l10n.pendingRecords(syncState.pendingCount)}';
              }

              return ListTile(
                leading: Icon(statusIcon, color: statusColor),
                title: Text(l10n.syncStatus),
                subtitle: Text(subtitle),
                trailing: syncState.isSyncing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        Icons.sync_rounded,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                onTap: () async {
                  final user = ref.read(authProvider);
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.createAccountToBackup)),
                    );
                    return;
                  }
                  if (!syncState.isOnline) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.offlineMode)),
                    );
                    return;
                  }

                  final notifier = ref.read(offlineSyncProvider.notifier);
                  try {
                    await notifier.syncNow();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.syncComplete),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.syncFailed(e.toString())),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                    }
                  }
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_forever_rounded,
              color: AppColors.danger,
            ),
            title: Text(l10n.clearAllData),
            subtitle: Text(l10n.deleteEverythingPermanently),
            onTap: () => _showClearDataDialog(context, ref),
          ),

            ],
          ),
          _SectionTitle(l10n.about),
          _SettingsGroup(
            children: [
          ListTile(
            leading: const Icon(Icons.info_rounded),
            title: Text(l10n.appVersion),
            trailing: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_rounded),
            title: Text(l10n.privacyPolicy),
          ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCompanyInfoRow(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    final onPrimaryContainer = Theme.of(context).colorScheme.onPrimaryContainer;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: onPrimaryContainer.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: onPrimaryContainer.withValues(alpha: 0.85),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditCompanyDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic company,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: company?.name);
    final gstinController = TextEditingController(text: company?.gstin);
    final taxRegistrationController = TextEditingController(
      text: company?.taxRegistrationNumber,
    );
    final phoneController = TextEditingController(text: company?.phone);
    final emailController = TextEditingController(text: company?.email);
    final addressController = TextEditingController(text: company?.address);
    final upiController = TextEditingController(text: company?.upiId);
    final termsController = TextEditingController(text: company?.termsText);
    final waController = TextEditingController(text: company?.whatsappLink);
    final igController = TextEditingController(text: company?.instagramLink);
    final fbController = TextEditingController(text: company?.facebookLink);
    final ytController = TextEditingController(text: company?.youtubeLink);

    String? logoPath = company?.logoPath;
    CountryConfig countryConfig =
        CountryRegistry.getConfig(company?.countryCode);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.editCompanyProfile),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo Picker
                Center(
                  child: GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (picked != null) {
                        setDialogState(() => logoPath = picked.path);
                      }
                    },
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                        image: logoPath != null
                            ? DecorationImage(
                                image: FileImage(File(logoPath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: logoPath == null
                          ? const Icon(
                              Icons.add_photo_alternate_rounded,
                              color: AppColors.primary,
                              size: 32,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (picked != null) {
                      setDialogState(() => logoPath = picked.path);
                    }
                  },
                  child: Text(logoPath == null ? 'Add Logo' : 'Change Logo'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.businessName),
                ),
                DropdownButtonFormField<CountryConfig>(
                  value: countryConfig,
                  decoration: InputDecoration(labelText: l10n.country),
                  items: CountryRegistry.configs.map((config) {
                    return DropdownMenuItem(
                      value: config,
                      child: Text(config.name),
                    );
                  }).toList(),
                  onChanged: (config) {
                    if (config == null) return;
                    setDialogState(() {
                      countryConfig = config;
                      gstinController.clear();
                      taxRegistrationController.clear();
                      company = (company as CompanyModel?)?.copyWith(
                        state: config.usesStates ? null : company?.state,
                        emirate: config.usesEmirates ? null : company?.emirate,
                      );
                    });
                  },
                ),
                if (countryConfig.countryCode == 'IN')
                  TextField(
                    controller: gstinController,
                    decoration: InputDecoration(labelText: l10n.gstin),
                    textCapitalization: TextCapitalization.characters,
                  )
                else
                  TextField(
                    controller: taxRegistrationController,
                    decoration: InputDecoration(
                      labelText: countryConfig.taxRegistrationLabel,
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                if (countryConfig.regions.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: countryConfig.usesStates
                        ? company?.state
                        : company?.emirate,
                    decoration: InputDecoration(
                      labelText: countryConfig.usesEmirates
                          ? l10n.emirate
                          : l10n.state,
                    ),
                    items: countryConfig.regions.map((region) {
                      return DropdownMenuItem(
                        value: region,
                        child: Text(region),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        if (countryConfig.usesStates) {
                          company = company?.copyWith(state: value);
                        } else {
                          company = company?.copyWith(emirate: value);
                        }
                      });
                    },
                  ),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(labelText: l10n.phone),
                  keyboardType: TextInputType.phone,
                ),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: l10n.email),
                  keyboardType: TextInputType.emailAddress,
                ),
                TextField(
                  controller: addressController,
                  decoration: InputDecoration(labelText: l10n.address),
                  maxLines: 2,
                ),
                TextField(
                  controller: upiController,
                  decoration: InputDecoration(
                    labelText: l10n.upiId,
                    hintText: l10n.forQROnInvoices,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l10n.termsTextOnInvoice,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
                ),
                TextField(
                  controller: termsController,
                  decoration: InputDecoration(
                    labelText: l10n.termsTextOnInvoice,
                    hintText: l10n.egTermsExample,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l10n.socialMediaLinks,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
                ),
                TextField(
                  controller: waController,
                  decoration: InputDecoration(
                    labelText: l10n.whatsappChannelLink,
                    hintText: 'https://whatsapp.com/channel/...',
                    prefixIcon: const Icon(Icons.chat_rounded),
                  ),
                ),
                TextField(
                  controller: igController,
                  decoration: InputDecoration(
                    labelText: l10n.instagramLink,
                    hintText: 'https://instagram.com/...',
                    prefixIcon: const Icon(Icons.camera_alt_rounded),
                  ),
                ),
                TextField(
                  controller: fbController,
                  decoration: InputDecoration(
                    labelText: l10n.facebookLink,
                    hintText: 'https://facebook.com/...',
                    prefixIcon: const Icon(Icons.facebook),
                  ),
                ),
                TextField(
                  controller: ytController,
                  decoration: InputDecoration(
                    labelText: l10n.youtubeLink,
                    hintText: 'https://youtube.com/...',
                    prefixIcon: const Icon(Icons.play_circle_fill),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final now = DateTime.now();
                final region = countryConfig.usesStates
                    ? (company as CompanyModel?)?.state
                    : (company as CompanyModel?)?.emirate;
                final updated =
                    (company as CompanyModel?)?.copyWith(
                      name: nameController.text.trim(),
                      gstin: countryConfig.countryCode == 'IN' &&
                              gstinController.text.trim().isNotEmpty
                          ? gstinController.text.trim()
                          : null,
                      taxRegistrationNumber: countryConfig.countryCode != 'IN' &&
                              taxRegistrationController.text.trim().isNotEmpty
                          ? taxRegistrationController.text.trim()
                          : null,
                      state: countryConfig.usesStates ? region : null,
                      emirate: countryConfig.usesEmirates ? region : null,
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                      email: emailController.text.trim().isEmpty
                          ? null
                          : emailController.text.trim(),
                      address: addressController.text.trim().isEmpty
                          ? null
                          : addressController.text.trim(),
                      upiId: upiController.text.trim().isEmpty
                          ? null
                          : upiController.text.trim(),
                      logoPath: logoPath,
                      termsText: termsController.text.trim().isEmpty
                          ? null
                          : termsController.text.trim(),
                      whatsappLink: waController.text.trim().isEmpty
                          ? null
                          : waController.text.trim(),
                      instagramLink: igController.text.trim().isEmpty
                          ? null
                          : igController.text.trim(),
                      facebookLink: fbController.text.trim().isEmpty
                          ? null
                          : fbController.text.trim(),
                      youtubeLink: ytController.text.trim().isEmpty
                          ? null
                          : ytController.text.trim(),
                      countryCode: countryConfig.countryCode,
                      currencyCode: countryConfig.currencyCode,
                      currencySymbol: countryConfig.currencySymbol,
                      taxRegimeCode: countryConfig.defaultTaxRegime.code,
                      updatedAt: now,
                    ) ??
                    CompanyModel(
                      id: const Uuid().v4(),
                      name: nameController.text.trim(),
                      createdAt: now,
                      updatedAt: now,
                    );
                await ref.read(companyProvider.notifier).saveCompany(updated);
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker(
    BuildContext context,
    WidgetRef ref,
    CompanyModel? company,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final currentConfig =
        CountryRegistry.getConfig(company?.countryCode);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  l10n.selectCountry,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ...CountryRegistry.configs.map((config) {
              return ListTile(
                leading: Text(
                  countryFlag(config.countryCode),
                  style: Theme.of(context).textTheme.headlineSmall!,
                ),
                title: Text(config.name),
                trailing: currentConfig.countryCode == config.countryCode
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: () async {
                  if (company == null ||
                      company.countryCode == config.countryCode) {
                    Navigator.pop(context);
                    return;
                  }
                  final oldCurrency = company.currencyCode;
                  final newCurrency = config.currencyCode;

                  // When the currency actually changes, ask whether to convert
                  // existing amounts (e.g. INR 1000 -> AED ~44) instead of just
                  // relabelling the same numbers in the new currency.
                  if (CurrencyConverter.isSupported(oldCurrency, newCurrency)) {
                    // Refresh rates first (live if online, else cached/default).
                    await ExchangeRateService.instance.ensureRatesLoaded();
                    final convert = await _confirmCurrencySwitch(
                      context,
                      oldCurrency,
                      newCurrency,
                    );
                    if (convert == null) return; // user cancelled
                    if (convert) {
                      await CurrencyMigrationService.instance
                          .migrate(oldCurrency, newCurrency);
                    }
                  }

                  final updated = company.copyWith(
                    countryCode: config.countryCode,
                    currencyCode: config.currencyCode,
                    currencySymbol: config.currencySymbol,
                    taxRegimeCode: config.defaultTaxRegime.code,
                    // Reset country-specific fields so the user can re-enter
                    // valid values for the new country.
                    gstin: config.countryCode == 'IN' ? company.gstin : null,
                    taxRegistrationNumber:
                        config.countryCode != 'IN' ? company.taxRegistrationNumber : null,
                    state: config.usesStates ? company.state : null,
                    emirate: config.usesEmirates ? company.emirate : null,
                    updatedAt: DateTime.now(),
                  );
                  await ref
                      .read(companyProvider.notifier)
                      .updateCompany(updated);

                  // Refresh cached lists so the UI shows converted amounts.
                  _invalidateDataProviders(ref);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Country updated')),
                    );
                    Navigator.pop(context);
                  }
                },
              );
            }),
          ],
          ),
        ),
      ),
    );
  }

  /// Asks the user how to handle the currency change.
  ///
  /// Returns `true` to convert amounts, `false` to only change the currency
  /// label, or `null` if the user cancelled.
  Future<bool?> _confirmCurrencySwitch(
    BuildContext context,
    String from,
    String to,
  ) {
    final rate = CurrencyConverter.rate(from, to);
    final sourceLabel = switch (CurrencyConverter.rateSource) {
      RateSource.live => 'live rate',
      RateSource.cached => 'saved rate (offline)',
      RateSource.defaultRates => 'default rate',
    };
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Convert amounts?'),
        content: Text(
          'Switching currency from $from to $to.\n\n'
          'All prices, balances and invoice totals will be converted using\n'
          '1 $from = ${rate.toStringAsFixed(4)} $to ($sourceLabel).\n\n'
          'Choose "Convert" to adjust the numbers, or "Label only" to keep '
          'the same numbers and just change the currency symbol.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Label only'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Convert'),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n?.language ?? 'Language',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                l10n?.chooseLanguage ?? 'Choose your preferred language',
              ),
            ),
            const Divider(),
            ListTile(
              leading: Text(
                '🇬🇧',
                style: Theme.of(context).textTheme.headlineSmall!,
              ),
              title: Text(l10n?.english ?? 'English'),
              trailing: ref.watch(localeProvider).languageCode == 'en'
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                    )
                  : null,
              onTap: () {
                ref.read(localeProvider.notifier).setLocale('en');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Text(
                '🇮🇳',
                style: Theme.of(context).textTheme.headlineSmall!,
              ),
              title: Text(l10n?.hindi ?? 'Hindi'),
              trailing: ref.watch(localeProvider).languageCode == 'hi'
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                    )
                  : null,
              onTap: () {
                ref.read(localeProvider.notifier).setLocale('hi');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Text(
                '🌾',
                style: Theme.of(context).textTheme.headlineSmall!,
              ),
              title: Text(l10n?.punjabi ?? 'Punjabi'),
              trailing: ref.watch(localeProvider).languageCode == 'pa'
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                    )
                  : null,
              onTap: () {
                ref.read(localeProvider.notifier).setLocale('pa');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showDashboardOptionsDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Consumer(
          builder: (context, ref, child) {
            final options = ref.watch(dashboardOptionsProvider);
            final subscription = ref.watch(subscriptionProvider);
            final availableOptions = allDashboardOptions.where((option) {
              final feature = featureForDashboardOption(option.id);
              if (feature == null) return true;
              return subscription.isFeatureAvailable(feature);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    ListTile(
                      title: Text(
                        l10n.dashboardOptions,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(l10n.dashboardOptionsSubtitle),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: availableOptions.length,
                        itemBuilder: (context, index) {
                          final option = availableOptions[index];
                          final isEnabled = options.isEnabled(option.id);
                          return SwitchListTile(
                            secondary: Icon(option.icon),
                            title: Text(
                              _dashboardOptionLabel(option.label, l10n),
                            ),
                            subtitle: option.isBasic
                                ? Text(
                                    l10n.basicOptionsLocked,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  )
                                : null,
                            value: isEnabled,
                            onChanged: option.isBasic
                                ? null
                                : (value) => ref
                                      .read(dashboardOptionsProvider.notifier)
                                      .setEnabled(option.id, value),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _dashboardOptionLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'totalSales':
        return l10n.totalSales;
      case 'receivable':
        return l10n.receivable;
      case 'netProfit':
        return l10n.netProfit;
      case 'salesOverview':
        return l10n.salesOverview;
      case 'recentInvoices':
        return l10n.recentInvoices;
      case 'partyOutstanding':
        return l10n.partyOutstanding;
      case 'lowStock':
        return l10n.lowStock;
      case 'newInvoice':
        return l10n.newInvoice;
      case 'addProduct':
        return l10n.addProduct;
      case 'addCustomer':
        return l10n.addCustomer;
      case 'purchasesSummary':
        return l10n.purchasesSummary;
      case 'expensesSummary':
        return l10n.expensesSummary;
      case 'purchases':
        return l10n.purchases;
      case 'expenses':
        return l10n.expenses;
      case 'gstReport':
        return l10n.gstReport;
      case 'stockAdj':
        return l10n.stockAdj;
      case 'outstanding':
        return l10n.outstanding;
      case 'itemProfit':
        return l10n.itemProfit;
      case 'inventoryVal':
        return l10n.inventoryVal;
      case 'delivery':
        return l10n.delivery;
      case 'rateCardShort':
        return l10n.rateCardShort;
      case 'balanceSheet':
        return l10n.balanceSheet;
      case 'gstExportShort':
        return l10n.gstExportShort;
      case 'scanBill':
        return l10n.scanBill;
      case 'dailySalesShort':
        return l10n.dailySalesShort;
      case 'monthlyProfitShort':
        return l10n.monthlyProfitShort;
      case 'bestProductsShort':
        return l10n.bestProductsShort;
      case 'stockMove':
        return l10n.stockMove;
      case 'eWayBill':
        return l10n.eWayBill;
      default:
        return key;
    }
  }

  void _showInvoiceStylePicker(
    BuildContext context,
    WidgetRef ref,
    CompanyModel? company,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  l10n.invoiceStyle,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l10n.chooseInvoiceLook),
            ),
            const Divider(),
            ...InvoiceStyle.values.map(
              (style) => ListTile(
                leading: Icon(
                  Icons.receipt_long_rounded,
                  color: company?.invoiceStyle == style
                      ? AppColors.primary
                      : context.cTextMuted,
                ),
                title: Text(style.displayName),
                subtitle: Text(
                  style.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: company?.invoiceStyle == style
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: () async {
                  if (company != null) {
                    final updated = company.copyWith(
                      invoiceStyle: style,
                      updatedAt: DateTime.now(),
                    );
                    await ref.read(companyProvider.notifier).saveCompany(updated);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
        ),
      ),
    );
  }

  String _formatLastSync(DateTime timestamp, AppLocalizations l10n) {
    final local = timestamp.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inSeconds < 60) return l10n.justNow;
    if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24 && now.day == local.day) {
      return l10n.hoursAgo(diff.inHours);
    }
    if (diff.inDays < 7) return l10n.daysAgo(diff.inDays);

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  void _showBackupOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.backupRestore,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.download_rounded,
                color: AppColors.success,
              ),
              title: Text(l10n.exportJsonBackup),
              subtitle: Text(l10n.shareAllDataAsJson),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final path = await JsonBackupService.exportAllData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.backupSaved(path))),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.exportFailed(e.toString()))),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_rounded, color: AppColors.info),
              title: Text(l10n.importJsonBackup),
              subtitle: Text(l10n.restoreFromJsonBackupFile),
              onTap: () {
                Navigator.pop(context);
                _showImportDialog(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.cloud_upload_rounded,
                color: AppColors.info,
              ),
              title: Text(l10n.saveAllDataToFirebase),
              subtitle: Text(l10n.backupToCloud),
              onTap: () async {
                Navigator.pop(context);

                final user = ref.read(authProvider);
                if (user == null) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.createAccountToBackup)),
                    );
                  }
                  return;
                }

                _showLoadingDialog(context, l10n.backingUpToCloud);

                try {
                  final result = await CloudBackupService.instance.backupAll();
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${l10n.backupComplete} (${result.total} records)',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.backupFailed(e.toString()))),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.cloud_download_rounded,
                color: AppColors.success,
              ),
              title: Text(l10n.downloadDataFromFirebase),
              subtitle: Text(l10n.restoreFromCloud),
              onTap: () async {
                Navigator.pop(context);

                final user = ref.read(authProvider);
                if (user == null) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.createAccountToBackup)),
                    );
                  }
                  return;
                }

                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(l10n.restoreFromCloud),
                    content: Text(l10n.restoreFromCloudConfirm),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(l10n.restore),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;
                if (!context.mounted) return;

                _showLoadingDialog(context, l10n.restoringFromCloud);

                try {
                  await CloudBackupService.instance.restoreAll();
                  _invalidateDataProviders(ref);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.restoreComplete),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.restoreFailed(e.toString())),
                        backgroundColor: AppColors.danger,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  void _invalidateDataProviders(WidgetRef ref) {
    ref.invalidate(companyProvider);
    ref.invalidate(customerProvider);
    ref.invalidate(productProvider);
    ref.invalidate(invoiceProvider);
    ref.invalidate(purchaseProvider);
    ref.invalidate(expenseProvider);
    ref.invalidate(creditNoteProvider);
    ref.invalidate(debitNoteProvider);
    ref.invalidate(stockAdjustmentProvider);
    ref.invalidate(deliveryChallanProvider);
    ref.invalidate(themeProvider);
    ref.invalidate(localeProvider);
    ref.invalidate(billLanguageProvider);
    ref.invalidate(subscriptionProvider);
    ref.invalidate(dashboardOptionsProvider);
  }

  void _showImportDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.importBackup),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.enterBackupPath),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: '/storage/emulated/0/Download/...',
                prefixIcon: Icon(Icons.folder_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final path = controller.text.trim();
              if (path.isEmpty) return;
              Navigator.pop(context);

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(l10n.importingData),
                    ],
                  ),
                ),
              );

              try {
                await JsonBackupService.importFromFile(path);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.importComplete),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.importFailed(e.toString())),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            child: Text(l10n.import),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.clearAllDataTitle),
        content: Text(l10n.clearAllDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () async {
              await DatabaseService().clearAll();
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              ref.invalidate(companyProvider);
              ref.invalidate(customerProvider);
              ref.invalidate(productProvider);
              ref.invalidate(invoiceProvider);
              ref.invalidate(purchaseProvider);
              ref.invalidate(expenseProvider);
              ref.invalidate(creditNoteProvider);
              ref.invalidate(debitNoteProvider);
              ref.invalidate(stockAdjustmentProvider);
              ref.invalidate(deliveryChallanProvider);
              ref.invalidate(themeProvider);
              ref.invalidate(localeProvider);
              ref.invalidate(billLanguageProvider);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.allDataCleared)));
              }
            },
            child: Text(l10n.clear),
          ),
        ],
      ),
    );
  }

  void _showSetPinDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.setPin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              decoration: InputDecoration(labelText: l10n.pinLabel),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
            TextField(
              controller: confirmController,
              decoration: InputDecoration(labelText: l10n.confirmPin),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final pin = pinController.text.trim();
              final confirm = confirmController.text.trim();
              if (pin.length != 4 || !RegExp(r'^\d{4}$').hasMatch(pin)) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.pinMustBe4Digits)));
                return;
              }
              if (pin != confirm) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.pinsDoNotMatch)));
                return;
              }
              await PinService().setPin(pin);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pinProtectionEnabled)),
                );
              }
            },
            child: Text(l10n.setPinShort),
          ),
        ],
      ),
    );
  }

  void _runTamperCheck(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tampered = ref.read(invoiceProvider.notifier).getTamperedInvoices();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.tamperCheck),
        content: tampered.isEmpty
            ? Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.allInvoicesValid),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_rounded,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 12),
                      Text(l10n.tamperedInvoicesFound),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...tampered.map((i) => Text('- ${i.invoiceNumber}')),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Future<bool> _getRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('reminders_enabled') ?? true;
  }

  Future<void> _setRemindersEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminders_enabled', value);
  }

  String _reminderDaysLabel(int days) {
    switch (days) {
      case 7:
        return 'Every 7 days';
      case 15:
        return 'Every 15 days';
      case 30:
        return 'Every 30 days';
      default:
        return 'Off';
    }
  }

  Future<int?> _showReminderDaysPicker(BuildContext context, int current) async {
    const options = <int>[0, 7, 15, 30];
    return showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reminder Frequency'),
        children: options.map((d) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, d),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: d == current
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.primary, size: 20)
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                Text(_reminderDaysLabel(d)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ExchangeRateTile extends StatefulWidget {
  final CompanyModel? company;
  const _ExchangeRateTile({this.company});

  @override
  State<_ExchangeRateTile> createState() => _ExchangeRateTileState();
}

class _ExchangeRateTileState extends State<_ExchangeRateTile> {
  bool _loading = false;
  DateTime? _lastUpdated;
  String? _fromCurrency;
  String? _toCurrency;

  @override
  void initState() {
    super.initState();
    _loadLastUpdated();
  }

  /// All currencies the app supports (deduplicated), sorted.
  List<String> get _currencies =>
      CountryRegistry.configs.map((c) => c.currencyCode).toSet().toList()
        ..sort();

  String get _defaultFrom => (widget.company != null &&
          _currencies.contains(widget.company!.currencyCode))
      ? widget.company!.currencyCode
      : (_currencies.isNotEmpty ? _currencies.first : 'INR');

  Future<void> _loadLastUpdated() async {
    final ts = await ExchangeRateService.instance.lastUpdated();
    if (mounted) setState(() => _lastUpdated = ts);
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await ExchangeRateService.instance.ensureRatesLoaded(forceRefresh: true);
    await _loadLastUpdated();
    if (mounted) setState(() => _loading = false);
  }

  String _relative(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Widget _currencyDropdown(
    String value,
    String label,
    ValueChanged<String?> onChanged,
  ) {
    return Expanded(
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            items: _currencies
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currencies.length < 2) return const SizedBox.shrink();

    final from = _fromCurrency ?? _defaultFrom;
    final to = _toCurrency ??
        _currencies.firstWhere((c) => c != from, orElse: () => from);
    final rate = CurrencyConverter.rate(from, to);
    final sourceLabel = switch (CurrencyConverter.rateSource) {
      RateSource.live => 'live',
      RateSource.cached => 'cached',
      RateSource.defaultRates => 'default',
    };
    final updatedText = _lastUpdated == null
        ? 'not updated yet'
        : 'updated ${_relative(_lastUpdated!)}';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? Colors.white : AppColors.accent;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.currency_exchange_rounded, color: accentColor, size: 22),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Exchange Rate',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.round),
                  ),
                  child: Text(
                    sourceLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (_loading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    icon: Icon(Icons.refresh_rounded, color: accentColor),
                    tooltip: 'Refresh rate',
                    visualDensity: VisualDensity.compact,
                    onPressed: _refresh,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // From / swap / To row — evenly balanced with a fixed-width swap.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _currencyDropdown(
                    from,
                    'From',
                    (v) => setState(() => _fromCurrency = v),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.swap_horiz_rounded,
                      color: scheme.onPrimaryContainer,
                      size: 20,
                    ),
                    tooltip: 'Swap',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                    padding: EdgeInsets.zero,
                    onPressed: () => setState(() {
                      _fromCurrency = to;
                      _toCurrency = from;
                    }),
                  ),
                ),
                  _currencyDropdown(
                    to,
                    'To',
                    (v) => setState(() => _toCurrency = v),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            // Result
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                '1 $from = ${rate.toStringAsFixed(4)} $to',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                updatedText,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A premium grouped container for a set of setting tiles. Renders tiles on a
/// rounded surface with thin dividers between them and no per-tile background,
/// matching the familiar iOS/material grouped-settings look.
class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(
          listTileTheme: const ListTileThemeData(
            tileColor: Colors.transparent,
            shape: RoundedRectangleBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
        ),
        child: Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 56),
                  child: Divider(
                    height: 1,
                    thickness: 0.5,
                    color: scheme.outlineVariant,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A refined, uppercase section title with a primary accent color.
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: scheme.primary,
        ),
      ),
    );
  }
}
