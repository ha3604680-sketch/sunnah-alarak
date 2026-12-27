/// Exact currency calculation helpers using integer halalas (1 SAR = 100 halalas)
/// to completely eliminate IEEE-754 floating-point rounding drift.
abstract final class CurrencyUtils {
  /// Converts a SAR amount to rounded integer halalas.
  static int toHalalas(double sar) => (sar * 100).round();

  /// Converts integer halalas back to SAR double.
  static double fromHalalas(int halalas) => halalas / 100.0;

  /// Rounds any double strictly to 2 decimal places (halala precision).
  static double roundSar(double value) => fromHalalas(toHalalas(value));

  /// Formats SAR value strictly to 2 decimals using `toStringAsFixed(2)`.
  static String formatAmount(double sar) => roundSar(sar).toStringAsFixed(2);

  /// Formats SAR value with localized currency label.
  static String formatSar(double sar, {required bool isArabic}) {
    final amount = formatAmount(sar);
    return isArabic ? '$amount ر.س' : '$amount SAR';
  }

  /// Calculates percentage discount safely in halalas.
  static int percentOfHalalas(int amountHalalas, double percent) {
    return (amountHalalas * percent / 100.0).round();
  }

  /// Calculates VAT in halalas for either tax-inclusive or tax-exclusive pricing.
  ///
  /// - If [pricesIncludeVat] is true: extracts VAT from [taxableHalalas]
  ///   `vat = taxable - (taxable / (1 + rate/100))`
  /// - If [pricesIncludeVat] is false: adds VAT on top of [taxableHalalas]
  ///   `vat = taxable * rate / 100`
  static int calculateVatHalalas({
    required int taxableHalalas,
    required double vatRatePercent,
    required bool pricesIncludeVat,
  }) {
    if (taxableHalalas <= 0 || vatRatePercent <= 0) return 0;
    if (pricesIncludeVat) {
      final net = (taxableHalalas * 100.0) / (100.0 + vatRatePercent);
      return taxableHalalas - net.round();
    }
    return (taxableHalalas * vatRatePercent / 100.0).round();
  }
}
