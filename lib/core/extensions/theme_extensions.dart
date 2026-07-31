import 'package:flutter/material.dart';

/// Theme-aware color helpers so screens adapt to light/dark mode automatically.
///
/// These read from the active Material 3 [ColorScheme] instead of hardcoded
/// hex values. Brand/semantic colors (primary, success, danger, info, warning,
/// secondary, accent) are designed to read well on both themes and can keep
/// using [AppColors] directly when a fixed accent is required.
extension ThemeContextX on BuildContext {
  ThemeData get _theme => Theme.of(this);

  /// The active Material 3 color scheme.
  ColorScheme get scheme => _theme.colorScheme;

  /// True when the dark theme is active.
  bool get isDark => _theme.brightness == Brightness.dark;

  /// Primary text/icon color.
  Color get cText => scheme.onSurface;

  /// Secondary (muted) text color – readable on both themes.
  Color get cTextSecondary => scheme.onSurfaceVariant;

  /// Tertiary (most muted) text color.
  Color get cTextMuted => scheme.onSurfaceVariant.withValues(alpha: 0.7);

  /// Card / sheet / elevated surface color.
  Color get cSurface => scheme.surfaceContainerLowest;

  /// Same as [cSurface]; kept for readability where a "card" is meant.
  Color get cCard => scheme.surfaceContainerLowest;

  /// Scaffold background color.
  Color get cBackground => scheme.surfaceContainerLow;

  /// Border color for outlines and boxes.
  Color get cBorder => scheme.outline;

  /// Divider / hairline color.
  Color get cDivider => scheme.outlineVariant;

  /// M3 primary container color (good for highlights/chips).
  Color get cPrimaryContainer => scheme.primaryContainer;

  /// M3 secondary container color (good for selected states).
  Color get cSecondaryContainer => scheme.secondaryContainer;

  /// M3 tertiary container color (good for accent highlights).
  Color get cTertiaryContainer => scheme.tertiaryContainer;

  /// M3 error container color.
  Color get cErrorContainer => scheme.errorContainer;

  /// M3 surface container high (elevated cards/sheets).
  Color get cSurfaceHigh => scheme.surfaceContainerHigh;
}
