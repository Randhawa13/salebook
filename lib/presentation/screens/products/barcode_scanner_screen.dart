import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/utils/platform_info.dart';
import '../../../generated/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/extensions/theme_extensions.dart';

/// Scans a barcode and returns the decoded value via `Navigator.pop`.
///
/// Mobile: opens the camera with `mobile_scanner`.
/// Desktop: presents a focused text field that captures either typed
/// input or USB HID barcode-scanner keystrokes (most desktop barcode
/// scanners emulate a keyboard and send a trailing Enter).
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  bool _isScanning = true;
  final _desktopController = TextEditingController();
  final _desktopFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!PlatformInfo.isMobile) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _desktopFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _desktopController.dispose();
    _desktopFocus.dispose();
    super.dispose();
  }

  void _submitDesktop([String? override]) {
    final value = (override ?? _desktopController.text).trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return PlatformInfo.isMobile ? _buildMobile(context) : _buildDesktop(context);
  }

  Widget _buildMobile(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanBarcode),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => MobileScannerController().toggleTorch(),
          ),
        ],
      ),
      body: _MobileScannerBody(
        onDetect: (value) {
          if (!_isScanning) return;
          if (value.isEmpty) return;
          setState(() => _isScanning = false);
          Navigator.of(context).pop(value);
        },
        isScanning: _isScanning,
        overlayHint: l10n.alignBarcodeWithinFrame,
      ),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.barcodeScannerTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                color: AppColors.primary.withValues(alpha: 0.06),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.usb_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.barcodeScannerUsbHint,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.barcodeScannerFocusField,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _desktopController,
                focusNode: _desktopFocus,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: l10n.barcodeScannerManualEntry,
                  prefixIcon: const Icon(Icons.qr_code_scanner_rounded),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _submitDesktop(),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _submitDesktop(),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Use this barcode'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const Spacer(),
              Text(
                l10n.barcodeScannerUnsupported,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall!
                    .copyWith(color: context.cTextMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileScannerBody extends StatelessWidget {
  final void Function(String value) onDetect;
  final bool isScanning;
  final String overlayHint;

  const _MobileScannerBody({
    required this.onDetect,
    required this.isScanning,
    required this.overlayHint,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            if (barcodes.isEmpty) return;
            onDetect(barcodes.first.rawValue ?? '');
          },
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Colors.black54,
                  child: Text(
                    overlayHint,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
