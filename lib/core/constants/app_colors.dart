import 'package:flutter/material.dart';

/// Brand color palette and fixed semantic colors used throughout SaleBook.
///
/// For theme-aware surfaces, text, and borders, prefer the [ColorScheme]
/// exposed by [ThemeData.colorScheme] via [BuildContext.scheme].
class AppColors {
  AppColors._();

  // Brand primary
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFDBEAFE);

  // Brand secondary
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryDark = Color(0xFF059669);
  static const Color secondaryLight = Color(0xFFD1FAE5);

  // Accent / warning
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFEF3C7);

  // Danger / error
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerLight = Color(0xFFFEE2E2);

  // Neutral surfaces (light theme defaults)
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Dividers & outlines
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Semantic status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ---------------------------------------------------------------------------
  // Material 3 tonal surface roles (light theme)
  // These map to the official M3 color tokens used by ColorScheme.
  // ---------------------------------------------------------------------------
  static const Color surfaceDim = Color(0xFFD7DBE0);
  static const Color surfaceBright = Color(0xFFF7F9FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F5F9);
  static const Color surfaceContainer = Color(0xFFE2E8F0);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFDEE2E6);

  // M3 primary tonal palette
  static const Color primary0 = Color(0xFF000000);
  static const Color primary10 = Color(0xFF001945);
  static const Color primary20 = Color(0xFF002E6C);
  static const Color primary30 = Color(0xFF0644B0);
  static const Color primary40 = Color(0xFF2563EB);
  static const Color primary50 = Color(0xFF447CF7);
  static const Color primary60 = Color(0xFF6696F9);
  static const Color primary70 = Color(0xFF8AB0FC);
  static const Color primary80 = Color(0xFFB0CDFD);
  static const Color primary90 = Color(0xFFD6E6FF);
  static const Color primary95 = Color(0xFFEEF3FF);
  static const Color primary99 = Color(0xFFFDFBFF);
  static const Color primary100 = Color(0xFFFFFFFF);

  // M3 secondary tonal palette
  static const Color secondary0 = Color(0xFF000000);
  static const Color secondary10 = Color(0xFF002114);
  static const Color secondary20 = Color(0xFF003822);
  static const Color secondary30 = Color(0xFF005234);
  static const Color secondary40 = Color(0xFF0D8A54);
  static const Color secondary50 = Color(0xFF10B981);
  static const Color secondary60 = Color(0xFF4CD18E);
  static const Color secondary70 = Color(0xFF77E5A8);
  static const Color secondary80 = Color(0xFF9DF8C1);
  static const Color secondary90 = Color(0xFFBFFFE1);
  static const Color secondary95 = Color(0xFFD8FFED);
  static const Color secondary99 = Color(0xFFF5FFF6);
  static const Color secondary100 = Color(0xFFFFFFFF);

  // M3 tertiary (used as accent in M3)
  static const Color tertiary = Color(0xFFF59E0B);
  static const Color tertiary0 = Color(0xFF000000);
  static const Color tertiary10 = Color(0xFF261900);
  static const Color tertiary20 = Color(0xFF3F2E00);
  static const Color tertiary30 = Color(0xFF5C4300);
  static const Color tertiary40 = Color(0xFF7A5C00);
  static const Color tertiary50 = Color(0xFF9A7600);
  static const Color tertiary60 = Color(0xFFBB9000);
  static const Color tertiary70 = Color(0xFFDAA927);
  static const Color tertiary80 = Color(0xFFF9C44A);
  static const Color tertiary90 = Color(0xFFFFE08E);
  static const Color tertiary95 = Color(0xFFFFF1C7);
  static const Color tertiary99 = Color(0xFFFFFBF7);
  static const Color tertiary100 = Color(0xFFFFFFFF);

  // M3 error tonal palette
  static const Color error0 = Color(0xFF000000);
  static const Color error10 = Color(0xFF410002);
  static const Color error20 = Color(0xFF690005);
  static const Color error30 = Color(0xFF93000A);
  static const Color error40 = Color(0xFFBA1A1A);
  static const Color error50 = Color(0xFFDE3730);
  static const Color error60 = Color(0xFFFF5449);
  static const Color error70 = Color(0xFFFF897D);
  static const Color error80 = Color(0xFFFFB4AB);
  static const Color error90 = Color(0xFFFFDAD6);
  static const Color error95 = Color(0xFFFFEDEA);
  static const Color error99 = Color(0xFFFFFBFF);
  static const Color error100 = Color(0xFFFFFFFF);

  // Dark theme surfaces
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceDim = Color(0xFF141B25);
  static const Color darkSurfaceBright = Color(0xFF344051);
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurfaceContainerLowest = Color(0xFF0B121F);
  static const Color darkSurfaceContainerLow = Color(0xFF111827);
  static const Color darkSurfaceContainer = Color(0xFF1E293B);
  static const Color darkSurfaceContainerHigh = Color(0xFF273345);
  static const Color darkSurfaceContainerHighest = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
}
