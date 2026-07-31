class Validators {
  Validators._();

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  /// Validates a phone number flexibly for international formats.
  static String? phoneInternational(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    if (!RegExp(r'^[+]?[0-9\s-]{7,15}$').hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? gstin(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$')
        .hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid 15-digit GSTIN';
    }
    return null;
  }

  /// Validates a UAE Tax Registration Number (TRN).
  /// TRNs are typically 15 digits.
  static String? trn(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[0-9]{15}$').hasMatch(value.trim())) {
      return 'Enter a valid 15-digit TRN';
    }
    return null;
  }

  /// Validates a generic tax registration number. For now lenient.
  static String? taxRegistration(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (value.trim().length < 5) {
      return 'Enter a valid tax registration number';
    }
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Enter a valid amount';
    }
    return null;
  }

  static String? positiveNumber(String? value, [String field = 'Quantity']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return '$field must be greater than 0';
    }
    return null;
  }

  static String? percentage(String? value, [String field = 'Tax rate']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0 || parsed > 100) {
      return '$field must be between 0 and 100';
    }
    return null;
  }
}
