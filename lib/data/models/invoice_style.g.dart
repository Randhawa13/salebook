// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_style.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvoiceStyleAdapter extends TypeAdapter<InvoiceStyle> {
  @override
  final int typeId = 10;

  @override
  InvoiceStyle read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return InvoiceStyle.classic;
      case 1:
        return InvoiceStyle.modern;
      case 2:
        return InvoiceStyle.minimal;
      case 3:
        return InvoiceStyle.professional;
      case 4:
        return InvoiceStyle.elegant;
      case 5:
        return InvoiceStyle.bold;
      case 6:
        return InvoiceStyle.compact;
      default:
        return InvoiceStyle.classic;
    }
  }

  @override
  void write(BinaryWriter writer, InvoiceStyle obj) {
    switch (obj) {
      case InvoiceStyle.classic:
        writer.writeByte(0);
        break;
      case InvoiceStyle.modern:
        writer.writeByte(1);
        break;
      case InvoiceStyle.minimal:
        writer.writeByte(2);
        break;
      case InvoiceStyle.professional:
        writer.writeByte(3);
        break;
      case InvoiceStyle.elegant:
        writer.writeByte(4);
        break;
      case InvoiceStyle.bold:
        writer.writeByte(5);
        break;
      case InvoiceStyle.compact:
        writer.writeByte(6);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceStyleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

const _$InvoiceStyleEnumMap = {
  InvoiceStyle.classic: 'classic',
  InvoiceStyle.modern: 'modern',
  InvoiceStyle.minimal: 'minimal',
  InvoiceStyle.professional: 'professional',
  InvoiceStyle.elegant: 'elegant',
  InvoiceStyle.bold: 'bold',
  InvoiceStyle.compact: 'compact',
};
