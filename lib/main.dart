import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'data/local/database_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android and iOS use their native config files (google-services.json /
  // GoogleService-Info.plist). Web, Windows, macOS and Linux need the
  // Dart options from firebase_options.dart.
  final options =
      kIsWeb ||
          (!kIsWeb &&
              (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
      ? DefaultFirebaseOptions.currentPlatform
      : null;

  // Firebase is optional. If the placeholder config in firebase_options.dart
  // is invalid (e.g. a fresh clone without `flutterfire configure`), the app
  // still launches and works fully offline — only Google sign-in / cloud
  // backup are disabled until real credentials are provided.
  Future<void> initFirebase() async {
    try {
      await Firebase.initializeApp(options: options);
    } catch (e, st) {
      debugPrint('Firebase init skipped: $e\n$st');
    }
  }

  await Future.wait([
    initFirebase(),
    DatabaseService().init(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  ]);

  runApp(const SaleBookApp());
}
