import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/subscription_provider.dart';
import '../../generated/app_localizations.dart';


/// Guards a feature behind the active subscription tier.
///
/// When [feature] is not available in the current tier, tapping the child
/// shows an upgrade dialog that redirects to the plans screen. When the
/// feature is available, the child's [onTap] callback runs normally.
class FeatureGuard extends ConsumerWidget {
  final SubscriptionFeature feature;
  final VoidCallback? onTap;
  final Widget child;

  const FeatureGuard({
    super.key,
    required this.feature,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider);
    final isAvailable = subscription.isFeatureAvailable(feature);

    return InkWell(
      onTap: isAvailable
          ? onTap
          : () => showUpgradeDialog(context, ref),
      child: child,
    );
  }

  static void showUpgradeDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.featureLocked),
        content: Text(l10n.featureLockedDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/buy-plan');
            },
            child: Text(l10n.viewPlans),
          ),
        ],
      ),
    );
  }
}

/// Convenience wrapper around a [ListTile] that guards its [onTap].
class FeatureGuardListTile extends ConsumerWidget {
  final SubscriptionFeature feature;
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const FeatureGuardListTile({
    super.key,
    required this.feature,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider);
    final isLocked = !subscription.isFeatureAvailable(feature);
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: isLocked
          ? Icon(Icons.lock_rounded, size: 18, color: scheme.outline)
          : trailing,
      onTap: () {
        if (isLocked) {
          FeatureGuard.showUpgradeDialog(context, ref);
        } else {
          onTap?.call();
        }
      },
    );
  }
}
