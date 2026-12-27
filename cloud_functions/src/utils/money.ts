/**
 * Exact integer halala math (1 SAR = 100 halalas) matching Flutter CurrencyUtils 1:1.
 */
export function toHalalas(sar: number): number {
  return Math.round(sar * 100);
}

export function fromHalalas(halalas: number): number {
  return Number((halalas / 100).toFixed(2));
}

export function formatSar(halalas: number): string {
  return fromHalalas(halalas).toFixed(2);
}

export function percentOfHalalas(amountHalalas: number, percent: number): number {
  return Math.round((amountHalalas * percent) / 100);
}

export function calculateVatHalalas(
  taxableHalalas: number,
  vatRatePercent: number,
  pricesIncludeVat: boolean
): number {
  if (taxableHalalas <= 0 || vatRatePercent <= 0) return 0;
  if (pricesIncludeVat) {
    const net = (taxableHalalas * 100) / (100 + vatRatePercent);
    return taxableHalalas - Math.round(net);
  }
  return Math.round((taxableHalalas * vatRatePercent) / 100);
}

export function normalizeSaudiWhatsapp(phone: string): string {
  const digits = phone.replace(/\D/g, "");
  if (digits.startsWith("9665") && digits.length === 12) return digits;
  if (digits.startsWith("05") && digits.length === 10) {
    return `966${digits.substring(1)}`;
  }
  return digits;
}
