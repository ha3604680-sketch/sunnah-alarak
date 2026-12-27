/// Input validation and normalization helpers tailored to Saudi Arabia.
abstract final class AppValidators {
  static final RegExp _localSaudiPhone = RegExp(r'^05\d{8}$');
  static final RegExp _intlSaudiPhone = RegExp(r'^\+?9665\d{8}$');
  static final RegExp _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');

  /// Strips spaces, dashes, and parentheses, and converts Arabic-Indic digits.
  static String cleanDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final ch in input.trim().split('')) {
      final idx1 = arabicIndic.indexOf(ch);
      final idx2 = easternArabic.indexOf(ch);
      if (idx1 != -1) {
        buffer.write(idx1);
      } else if (idx2 != -1) {
        buffer.write(idx2);
      } else if (ch != ' ' && ch != '-' && ch != '(' && ch != ')') {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  /// Validates Saudi mobile numbers (`05xxxxxxxx` or `+9665xxxxxxxx`).
  static bool isValidSaudiPhone(String input) {
    final cleaned = cleanDigits(input);
    return _localSaudiPhone.hasMatch(cleaned) ||
        _intlSaudiPhone.hasMatch(cleaned);
  }

  /// Normalizes a valid Saudi mobile number to `05xxxxxxxx` (10 digits).
  static String normalizeSaudiPhoneLocal(String input) {
    final cleaned = cleanDigits(input);
    if (_localSaudiPhone.hasMatch(cleaned)) return cleaned;
    if (cleaned.startsWith('+9665') && cleaned.length == 13) {
      return '0${cleaned.substring(4)}';
    }
    if (cleaned.startsWith('9665') && cleaned.length == 12) {
      return '0${cleaned.substring(3)}';
    }
    return cleaned;
  }

  /// Normalizes a valid Saudi mobile number to E.164 (`+9665xxxxxxxx`).
  static String normalizeSaudiPhoneE164(String input) {
    final local = normalizeSaudiPhoneLocal(input);
    if (_localSaudiPhone.hasMatch(local)) {
      return '+966${local.substring(1)}';
    }
    return cleanDigits(input);
  }

  /// Normalizes a Saudi phone number for `wa.me` links (`9665xxxxxxxx`).
  static String normalizeSaudiPhoneWhatsapp(String input) {
    final e164 = normalizeSaudiPhoneE164(input);
    return e164.replaceFirst('+', '');
  }

  static bool isValidEmail(String input) =>
      _emailRegex.hasMatch(input.trim());

  static bool isValidName(String input) => input.trim().length >= 2;

  /// Compares semantic versions (`1.0.0` < `1.2.0`).
  static bool isVersionLower(String current, String minimum) {
    final cParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final mParts = minimum.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final c = i < cParts.length ? cParts[i] : 0;
      final m = i < mParts.length ? mParts[i] : 0;
      if (c < m) return true;
      if (c > m) return false;
    }
    return false;
  }
}
