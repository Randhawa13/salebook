import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/platform_info.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ocr_parser.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../generated/app_localizations.dart';
import '../purchases/create_purchase_screen.dart';
import 'custom_crop_screen.dart';

class OcrScanScreen extends ConsumerStatefulWidget {
  const OcrScanScreen({super.key});

  @override
  ConsumerState<OcrScanScreen> createState() => _OcrScanScreenState();
}

class _OcrScanScreenState extends ConsumerState<OcrScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();
  bool _isProcessing = false;
  String? _imagePath;
  String? _croppedImagePath;
  String? _recognizedText;
  Map<String, dynamic>? _parsedData;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _scanDocument() async {
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.cameraPermissionRequired)));
      }
      return;
    }

    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 95,
    );
    if (picked == null) return;

    await _cropAndProcess(picked.path);
  }

  Future<void> _pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 95,
    );
    if (picked == null) return;

    await _cropAndProcess(picked.path);
  }

  Future<void> _cropAndProcess(String sourcePath) async {
    setState(() {
      _imagePath = sourcePath;
      _croppedImagePath = null;
      _isProcessing = true;
      _recognizedText = null;
      _parsedData = null;
    });

    final croppedPath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => CustomCropScreen(imagePath: sourcePath),
      ),
    );

    if (croppedPath == null) {
      setState(() => _isProcessing = false);
      return;
    }

    setState(() => _croppedImagePath = croppedPath);
    await _processImage(croppedPath);
  }

  Future<void> _reCrop() async {
    if (_imagePath == null) return;
    await _cropAndProcess(_imagePath!);
  }

  Future<void> _processImage(String path) async {
    try {
      final inputImage = InputImage.fromFilePath(path);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      final text = recognizedText.text;
      final parsed = OcrParser.parseBillText(text);

      if (mounted) {
        setState(() {
          _recognizedText = text;
          _parsedData = parsed;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${l10n.ocrFailed}: $e')));
      }
    }
  }

  void _createPurchase() {
    if (_parsedData == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePurchaseScreen(
          prefillSupplier: _parsedData!['vendorName'] ?? '',
          prefillAmount: _parsedData!['totalAmount'],
          prefillDate: _parsedData!['billDate'],
        ),
      ),
    );
  }

  void _reset() {
    setState(() {
      _imagePath = null;
      _croppedImagePath = null;
      _recognizedText = null;
      _parsedData = null;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // On desktop platforms, on-device OCR is not available — present a
    // clear message and a shortcut to manual purchase entry.
    if (!PlatformInfo.isMobile) {
      return _buildDesktopUnavailable(theme, l10n);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanBillInvoice),
        actions: [
          if (_imagePath != null)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _reset,
              tooltip: l10n.scanNew,
            ),
        ],
      ),
      body: _imagePath == null ? _buildEmptyState() : _buildResultView(theme),
      bottomNavigationBar: _imagePath == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (_croppedImagePath != null &&
                        _parsedData == null &&
                        !_isProcessing)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _reCrop,
                          icon: const Icon(Icons.crop_rounded),
                          label: Text(l10n.reCrop),
                        ),
                      ),
                    if (_parsedData != null) ...[
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _createPurchase,
                          icon: const Icon(Icons.add_shopping_cart_rounded),
                          label: Text(l10n.createPurchase),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDesktopUnavailable(ThemeData theme, AppLocalizations l10n) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanBillInvoice)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.document_scanner_outlined,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.ocrDesktopHelpTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.ocrDesktopHelpBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.ocrUnsupportedOnPlatform,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreatePurchaseScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(l10n.createPurchase),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 160,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Stack(
              children: [
                // Corner markers
                Positioned(top: 8, left: 8, child: _cornerMarker(true, true)),
                Positioned(top: 8, right: 8, child: _cornerMarker(true, false)),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: _cornerMarker(false, true),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: _cornerMarker(false, false),
                ),
                const Center(
                  child: Icon(
                    Icons.document_scanner_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.scanSupplierBill,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              l10n.positionBillFrame,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _scanDocument,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: Text(l10n.scanWithCamera),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickFromGallery,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: Text(l10n.pickFromGallery),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cornerMarker(bool top, bool left) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(color: AppColors.primary, width: 3)
              : BorderSide.none,
          bottom: !top
              ? const BorderSide(color: AppColors.primary, width: 3)
              : BorderSide.none,
          left: left
              ? const BorderSide(color: AppColors.primary, width: 3)
              : BorderSide.none,
          right: !left
              ? const BorderSide(color: AppColors.primary, width: 3)
              : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildResultView(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image preview with crop button
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Image.file(
                  File(_croppedImagePath ?? _imagePath!),
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    if (_croppedImagePath != null)
                      _buildImageBadge('CROPPED', AppColors.success),
                    if (_isProcessing)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _buildImageBadge(
                          'READING...',
                          AppColors.warning,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action buttons row
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _reCrop,
                  icon: const Icon(Icons.crop_rounded, size: 18),
                  label: Text(l10n.reCrop),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scanDocument,
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: Text(l10n.newScan),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Processing indicator
          if (_isProcessing) ...[
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.readingText),
                ],
              ),
            ),
          ],

          // Parsed Results
          if (_parsedData != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.success),
                      const SizedBox(width: 8),
                      Text(
                        l10n.extractedDetails,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildDataRow(
                    l10n.vendor,
                    _parsedData!['vendorName'] ?? l10n.notDetected,
                  ),
                  _buildDataRow(
                    l10n.amount,
                    _parsedData!['totalAmount'] != null
                        ? CurrencyFormatter.format(
                            _parsedData!['totalAmount'] as double,
                            countryCode: CountryRegistry.getConfig(
                              ref.read(companyProvider)?.countryCode,
                            ).countryCode,
                          )
                        : l10n.notDetected,
                  ),
                  _buildDataRow(
                    l10n.date,
                    _parsedData!['billDate'] != null
                        ? '${_parsedData!['billDate'].day}/${_parsedData!['billDate'].month}/${_parsedData!['billDate'].year}'
                        : l10n.notDetected,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Raw text
          if (_recognizedText != null && _recognizedText!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.recognizedText,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () {
                    final text = _recognizedText!;
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => DraggableScrollableSheet(
                        initialChildSize: 0.7,
                        expand: false,
                        builder: (_, controller) => Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.fullRecognizedText,
                                style: Theme.of(context).textTheme.titleLarge!
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: SingleChildScrollView(
                                  controller: controller,
                                  child: SelectableText(
                                    text,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall!,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.open_in_full_rounded, size: 16),
                  label: Text(l10n.viewFull),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                _recognizedText!,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall!,
              ),
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildImageBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
