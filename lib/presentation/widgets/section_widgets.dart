import 'package:flutter/material.dart';
import '../../core/constants/app_radius.dart';

/// A premium grouped container for a set of tiles/rows. Renders children on a
/// rounded surface with thin dividers between them and no per-tile background,
/// matching the grouped-settings look used across the app.
///
/// Reusable so any screen can present grouped options consistently.
class SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets margin;

  const SettingsGroup({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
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
///
/// Use to label grouped sections consistently across screens.
class SectionTitle extends StatelessWidget {
  final String text;
  final EdgeInsets padding;

  const SectionTitle(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(24, 22, 16, 8),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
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
