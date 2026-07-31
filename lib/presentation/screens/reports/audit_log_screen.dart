import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/services/audit_log_service.dart';
import '../../../data/models/audit_log_model.dart';
import '../../../generated/app_localizations.dart';

class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = AuditLogService().getLogs();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.auditLog)),
      body: logs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 64, color: context.cTextMuted),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noAuditLogs,
                    style: Theme.of(context).textTheme.bodyMedium!,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                return _AuditLogCard(
                  log: logs[index],
                  theme: theme,
                  countryCode: company?.countryCode,
                );
              },
            ),
    );
  }
}

class _AuditLogCard extends StatelessWidget {
  final AuditLogModel log;
  final ThemeData theme;
  final String? countryCode;

  const _AuditLogCard({
    required this.log,
    required this.theme,
    this.countryCode,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getActionColor(log.action);
    final icon = _getActionIcon(log.action);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.action,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${log.entityType}: ${log.entityName ?? log.entityId}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (log.amount != null)
                    Text(
                      '${l10n.amount}: ${CurrencyFormatter.format(log.amount!, countryCode: countryCode)}',
                      style: Theme.of(context).textTheme.bodySmall!,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '${log.timestamp.day}/${log.timestamp.month}/${log.timestamp.year} ${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.labelSmall!,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getActionColor(String action) {
    if (action.contains('CREATE')) return AppColors.success;
    if (action.contains('DELETE')) return AppColors.danger;
    if (action.contains('PAYMENT')) return AppColors.info;
    if (action.contains('CLEAR')) return AppColors.warning;
    return theme.colorScheme.onSurfaceVariant;
  }

  IconData _getActionIcon(String action) {
    if (action.contains('INVOICE')) return Icons.receipt_rounded;
    if (action.contains('PRODUCT')) return Icons.inventory_2;
    if (action.contains('CUSTOMER')) return Icons.person_rounded;
    if (action.contains('PURCHASE')) return Icons.shopping_cart_rounded;
    if (action.contains('EXPENSE')) return Icons.money_off_rounded;
    if (action.contains('PAYMENT')) return Icons.payment_rounded;
    return Icons.history_rounded;
  }
}
