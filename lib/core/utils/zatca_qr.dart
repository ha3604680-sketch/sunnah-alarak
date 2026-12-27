import 'dart:convert';
import 'dart:typed_data';

/// Saudi ZATCA (Fatoora) Phase 1 QR Code Base64 TLV encoder.
///
/// Tags mandated by ZATCA:
/// 1: Seller's name (UTF-8)
/// 2: Seller's VAT registration number (15 digits)
/// 3: Timestamp of invoice (ISO-8601 UTC string)
/// 4: Invoice total including VAT (2 decimal places)
/// 5: VAT total amount (2 decimal places)
abstract final class ZatcaQrEncoder {
  static String encode({
    required String sellerName,
    required String vatNumber,
    required DateTime timestamp,
    required double totalWithVat,
    required double vatAmount,
  }) {
    final builder = BytesBuilder(copy: false);
    _writeTlv(builder, 1, sellerName.trim());
    _writeTlv(builder, 2, vatNumber.trim());
    _writeTlv(builder, 3, timestamp.toUtc().toIso8601String());
    _writeTlv(builder, 4, totalWithVat.toStringAsFixed(2));
    _writeTlv(builder, 5, vatAmount.toStringAsFixed(2));
    return base64Encode(builder.toBytes());
  }

  static void _writeTlv(BytesBuilder builder, int tag, String value) {
    final valueBytes = utf8.encode(value);
    if (valueBytes.length > 255) {
      final truncated = valueBytes.sublist(0, 255);
      builder.addByte(tag);
      builder.addByte(truncated.length);
      builder.add(truncated);
      return;
    }
    builder.addByte(tag);
    builder.addByte(valueBytes.length);
    builder.add(valueBytes);
  }
}
