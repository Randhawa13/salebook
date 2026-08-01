import 'dart:convert';

/// ESC/POS command builder for 58mm and 80mm thermal printers.
///
/// Produces raw bytes that can be sent over Bluetooth (mobile), TCP
/// (desktop network printers), or USB (desktop).
class EscPosBuilder {
  final List<int> _bytes = [];

  // ESC/POS control codes
  static const int _esc = 0x1B;
  static const int _gs = 0x1D;

  // Alignment
  static const List<int> _alignLeft = [_esc, 0x61, 0x00];
  static const List<int> _alignCenter = [_esc, 0x61, 0x01];
  static const List<int> _alignRight = [_esc, 0x61, 0x02];

  // Text size: width/height multipliers (each 0..7, 0 = normal)
  static List<int> _textSize(int w, int h) =>
      [_esc, 0x21, ((w & 0x07) << 4) | (h & 0x07)];

  // Bold
  static const List<int> _boldOn = [_esc, 0x45, 0x01];
  static const List<int> _boldOff = [_esc, 0x45, 0x00];

  // Initialize printer
  static const List<int> _init = [_esc, 0x40];

  EscPosBuilder() {
    _bytes.addAll(_init);
  }

  List<int> get bytes => List.unmodifiable(_bytes);

  EscPosBuilder init() {
    _bytes.addAll(_init);
    return this;
  }

  EscPosBuilder alignLeft() {
    _bytes.addAll(_alignLeft);
    return this;
  }

  EscPosBuilder alignCenter() {
    _bytes.addAll(_alignCenter);
    return this;
  }

  EscPosBuilder alignRight() {
    _bytes.addAll(_alignRight);
    return this;
  }

  EscPosBuilder bold([bool on = true]) {
    _bytes.addAll(on ? _boldOn : _boldOff);
    return this;
  }

  EscPosBuilder textSize(int width, int height) {
    _bytes.addAll(_textSize(width, height));
    return this;
  }

  EscPosBuilder text(String content, {bool bold = false, int? size}) {
    if (bold) _bytes.addAll(_boldOn);
    if (size != null) _bytes.addAll(_textSize(size, size));
    _bytes.addAll(utf8.encode(content));
    if (size != null) _bytes.addAll(_textSize(0, 0));
    if (bold) _bytes.addAll(_boldOff);
    return this;
  }

  EscPosBuilder line(String content,
      {EscPosAlign align = EscPosAlign.left, bool bold = false}) {
    switch (align) {
      case EscPosAlign.left:
        alignLeft();
        break;
      case EscPosAlign.center:
        alignCenter();
        break;
      case EscPosAlign.right:
        alignRight();
        break;
    }
    if (bold) _bytes.addAll(_boldOn);
    _bytes.addAll(utf8.encode(content));
    _bytes.addAll(utf8.encode('\n'));
    if (bold) _bytes.addAll(_boldOff);
    return this;
  }

  EscPosBuilder newline([int count = 1]) {
    for (var i = 0; i < count; i++) {
      _bytes.addAll(utf8.encode('\n'));
    }
    return this;
  }

  EscPosBuilder separator([int paperWidth = 58]) {
    final chars = paperWidth <= 58 ? '-' * 32 : '-' * 48;
    return line(chars, align: EscPosAlign.center);
  }

  /// Three-column row (left label, middle qty/empty, right value).
  EscPosBuilder row(String left, String mid, String right,
      {int paperWidth = 58, bool bold = false}) {
    final maxChars = paperWidth <= 58 ? 32 : 48;
    final midVal = mid.isEmpty ? '' : mid.padLeft(4);
    final rightVal = right.padLeft(10);
    final available = maxChars - midVal.length - rightVal.length - 2;
    final leftTrimmed = left.length > available
        ? left.substring(0, available)
        : left.padRight(available);
    return line('$leftTrimmed $midVal $rightVal', bold: bold);
  }

  EscPosBuilder totalLine(String label, String value,
      {int paperWidth = 58, bool bold = true}) {
    final maxChars = paperWidth <= 58 ? 32 : 48;
    final padLen = maxChars - label.length - value.length - 1;
    final padding = padLen > 0 ? ' ' * padLen : ' ';
    return line('$label:$padding$value', bold: bold);
  }

  EscPosBuilder feed([int lines = 1]) {
    for (var i = 0; i < lines; i++) {
      _bytes.addAll(utf8.encode('\n'));
    }
    return this;
  }

  EscPosBuilder cut({bool partial = false}) {
    // GS V m — full (m=0) or partial (m=1) cut
    _bytes.addAll([_gs, 0x56, partial ? 0x01 : 0x00]);
    return this;
  }
}

enum EscPosAlign { left, center, right }
