import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart'
    as mlkit;

import 'platform_info.dart';

/// Cross-platform on-device OCR abstraction.
///
/// Today this is a thin wrapper around `google_mlkit_text_recognition`
/// (mobile only). On desktop platforms the [OcrService] throws a
/// descriptive [UnsupportedError] — the UI surfaces a clear "use a
/// mobile device" message and offers manual entry instead, which is
/// faster than OCR for keyboard-equipped desktop users.
///
/// When adding desktop OCR later, implement this on Windows / macOS /
/// Linux (e.g. via `flusseract` or the Windows.Media.Ocr FFI bindings)
/// and switch on [PlatformInfo.isDesktop] in [createOcrService].
abstract class OcrService {
  Future<String> recognizeText(String imagePath);
  Future<void> close();
}

class MlKitOcrService implements OcrService {
  final mlkit.TextRecognizer _recognizer = mlkit.TextRecognizer();

  @override
  Future<String> recognizeText(String imagePath) async {
    final input = mlkit.InputImage.fromFilePath(imagePath);
    final result = await _recognizer.processImage(input);
    return result.text;
  }

  @override
  Future<void> close() => _recognizer.close();
}

class UnsupportedOcrService implements OcrService {
  final String message;

  UnsupportedOcrService([this.message = 'OCR is not available on this platform.']);

  @override
  Future<String> recognizeText(String imagePath) =>
      throw UnsupportedError(message);

  @override
  Future<void> close() async {}
}

OcrService createOcrService() {
  if (PlatformInfo.isMobile) {
    return MlKitOcrService();
  }
  return UnsupportedOcrService(
    'On-device OCR is not available on ${PlatformInfo.label}. '
    'Use a mobile device to scan receipts, or enter the details manually.',
  );
}
