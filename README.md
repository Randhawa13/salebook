# SaleBook

SaleBook — GST Billing & Inventory app for small businesses. Built with Flutter,
runs on Android, iOS, **Windows**, macOS, Linux, and Web.

## Building the Windows PC version

`flutter build windows` only runs on a Windows host. From macOS/Linux you'll
need either a Windows machine or a CI runner.

### Build locally on Windows

Requires Flutter 3.41+ and Visual Studio 2022 with the "Desktop development
with C++" workload.

```powershell
git clone https://github.com/<owner>/salebook
cd salebook
flutter pub get
.\scripts\build_windows.ps1
```

The script:

1. Runs `flutter pub get`
2. Generates Hive adapters (`build_runner`)
3. Generates localizations
4. Strips the `firebase_auth` plugin from the generated Windows plugin list
   (firebase_auth 5.2.0 fails to compile on MSVC 14.3x+ — Windows users can
   use the app fully offline; only Google sign-in and cloud backup are
   affected)
5. Runs `flutter build windows --release`
6. Zips the output to `dist\salebook-windows.zip`

Outputs:

- `build\windows\x64\runner\Release\salebook.exe` — the desktop binary
- `dist\salebook-windows.zip` — distributable archive

### Build via CI

Push a tag matching `v*` to trigger `.github/workflows/release-windows.yml`,
which produces a GitHub Release with `salebook-windows.zip` attached.

Or run `.github/workflows/build-windows.yml` manually from the Actions tab to
get the build artifact without making a release.

### Notes for Windows users

- Bluetooth printing (`bluetooth_print`), OCR (`google_mlkit_text_recognition`)
  and the mobile barcode scanner (`mobile_scanner`) are mobile-only and not
  available on Windows. The app detects desktop platforms and hides the
  relevant UI entries.
- `pdf`, `printing`, `excel`, `share_plus`, `url_launcher`, `path_provider`,
  `shared_preferences`, `connectivity_plus`, and `cloud_firestore` are all
  fully supported on Windows.

## Other platforms

```bash
flutter run -d android      # Android device/emulator
flutter run -d ios          # iOS simulator (macOS only)
flutter run -d macos        # macOS desktop
flutter run -d linux        # Linux desktop
flutter run -d chrome       # Web
```

## Project layout

```
lib/
  app.dart            # MaterialApp + theme + l10n
  main.dart           # entry point, Firebase init, Hive init
  core/               # constants, utils, country config
  data/               # Hive models + repository
  domain/             # Riverpod providers + services
  presentation/       # screens, dialogs, widgets
  routes/             # named routes
  generated/          # l10n (committed)
windows/              # Windows desktop runner
macos/                # macOS desktop runner
linux/                # Linux desktop runner
web/                  # Web runner
scripts/
  build_windows.ps1   # Windows release build (preferred)
  build_windows.cmd   # CMD wrapper for build_windows.ps1
.github/workflows/
  build-windows.yml   # build on push / manual dispatch
  release-windows.yml # build + GitHub release on v* tag
```
