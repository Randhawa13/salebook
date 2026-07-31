import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoice_style.g.dart';

@HiveType(typeId: 10)
@JsonEnum(alwaysCreate: true)
enum InvoiceStyle {
  @HiveField(0)
  classic,

  @HiveField(1)
  modern,

  @HiveField(2)
  minimal,

  @HiveField(3)
  professional,

  @HiveField(4)
  elegant,

  @HiveField(5)
  bold,

  @HiveField(6)
  compact,
}

extension InvoiceStyleExtension on InvoiceStyle {
  String get displayName {
    switch (this) {
      case InvoiceStyle.classic:
        return 'Classic';
      case InvoiceStyle.modern:
        return 'Modern';
      case InvoiceStyle.minimal:
        return 'Minimal';
      case InvoiceStyle.professional:
        return 'Professional';
      case InvoiceStyle.elegant:
        return 'Elegant';
      case InvoiceStyle.bold:
        return 'Bold';
      case InvoiceStyle.compact:
        return 'Compact';
    }
  }

  String get description {
    switch (this) {
      case InvoiceStyle.classic:
        return 'Traditional blue-themed layout with bordered tables';
      case InvoiceStyle.modern:
        return 'Clean design with colored accent sidebar';
      case InvoiceStyle.minimal:
        return 'Simple and clean with minimal borders';
      case InvoiceStyle.professional:
        return 'Corporate dark header with structured sections';
      case InvoiceStyle.elegant:
        return 'Premium rose-gold look with refined spacing';
      case InvoiceStyle.bold:
        return 'High-contrast dark theme with strong accents';
      case InvoiceStyle.compact:
        return 'Space-saving layout that fits many items per page';
    }
  }
}
