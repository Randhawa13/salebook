import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform detection helpers used to swap in desktop-friendly
/// implementations of mobile-only features (Bluetooth printing,
/// camera barcode scanning, ML Kit OCR).
class PlatformInfo {
  PlatformInfo._();

  /// True on iOS, Android, and other touch-first form factors.
  static bool get isMobile {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// True on Windows, macOS, Linux.
  static bool get isDesktop {
    if (kIsWeb) return false;
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  static bool get isWindows {
    if (kIsWeb) return false;
    return Platform.isWindows;
  }

  static bool get isMacos {
    if (kIsWeb) return false;
    return Platform.isMacOS;
  }

  static bool get isLinux {
    if (kIsWeb) return false;
    return Platform.isLinux;
  }

  static bool get isAndroid {
    if (kIsWeb) return false;
    return Platform.isAndroid;
  }

  static bool get isIos {
    if (kIsWeb) return false;
    return Platform.isIOS;
  }

  /// User-facing label for the current platform.
  static String get label {
    if (kIsWeb) return 'Web';
    if (isWindows) return 'Windows';
    if (isMacos) return 'macOS';
    if (isLinux) return 'Linux';
    if (isAndroid) return 'Android';
    if (isIos) return 'iOS';
    return 'Unknown';
  }
}
