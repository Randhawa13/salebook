
class OcrParser {
  OcrParser._();

  static Map<String, dynamic> parseBillText(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    String? vendorName;
    double? totalAmount;
    DateTime? billDate;

    // Vendor name: usually first non-empty line
    if (lines.isNotEmpty) {
      vendorName = lines.first;
    }

    // Look for total amount
    for (final line in lines) {
      final upper = line.toUpperCase();
      if (upper.contains('TOTAL') || upper.contains('GRAND TOTAL') || upper.contains('AMOUNT') || upper.contains('BILL')) {
        final amount = _extractAmount(line);
        if (amount != null) {
          totalAmount = amount;
        }
      }
    }

    // If no total found with keywords, look for the largest amount
    if (totalAmount == null) {
      double? maxAmount;
      for (final line in lines) {
        final amount = _extractAmount(line);
        if (amount != null && (maxAmount == null || amount > maxAmount)) {
          maxAmount = amount;
        }
      }
      totalAmount = maxAmount;
    }

    // Look for date
    for (final line in lines) {
      final date = _extractDate(line);
      if (date != null) {
        billDate = date;
        break;
      }
    }

    return {
      'vendorName': vendorName,
      'totalAmount': totalAmount,
      'billDate': billDate,
      'rawText': text,
    };
  }

  static double? _extractAmount(String line) {
    // Match patterns like ₹1,234.56 or Rs. 1234 or 1,234.56 or 1234.00
    final regex = RegExp(r'[₹Rs\.\s]*([\d,]+\.?\d*)', caseSensitive: false);
    final matches = regex.allMatches(line);
    double? best;
    for (final match in matches) {
      final raw = match.group(1)?.replaceAll(',', '');
      final val = double.tryParse(raw ?? '');
      if (val != null && val > 0) {
        if (best == null || val > best) {
          best = val;
        }
      }
    }
    return best;
  }

  static DateTime? _extractDate(String line) {
    final patterns = [
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})'), // dd/mm/yyyy or dd-mm-yy
      RegExp(r'(\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+(\d{2,4})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        try {
          if (match.groupCount >= 3 && pattern.pattern.contains('Jan')) {
            final day = int.parse(match.group(1)!);
            final monthStr = match.group(2)!;
            final year = int.parse(match.group(3)!);
            final month = _monthFromString(monthStr);
            final fullYear = year < 100 ? 2000 + year : year;
            return DateTime(fullYear, month, day);
          } else {
            final day = int.parse(match.group(1)!);
            final month = int.parse(match.group(2)!);
            final year = int.parse(match.group(3)!);
            final fullYear = year < 100 ? 2000 + year : year;
            return DateTime(fullYear, month, day);
          }
        } catch (_) {}
      }
    }
    return null;
  }

  static int _monthFromString(String month) {
    const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
    return months.indexOf(month.toLowerCase().substring(0, 3)) + 1;
  }
}
