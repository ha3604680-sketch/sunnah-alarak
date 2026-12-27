/**
 * Saudi ZATCA Phase 1 Base64 TLV QR Code Generator (Server-side).
 * Tags:
 * 1: Seller Name
 * 2: VAT Number (15 digits)
 * 3: Timestamp (ISO-8601 UTC)
 * 4: Invoice Total (with VAT, 2 decimals)
 * 5: VAT Amount (2 decimals)
 */
function encodeTlvField(tag: number, value: string): Buffer {
  const valBuf = Buffer.from(value.trim(), "utf8").subarray(0, 255);
  return Buffer.concat([
    Buffer.from([tag]),
    Buffer.from([valBuf.length]),
    valBuf,
  ]);
}

export function generateZatcaQrBase64(params: {
  sellerName: string;
  vatNumber: string;
  timestampIso: string;
  totalWithVat: number;
  vatAmount: number;
}): string {
  const tlv = Buffer.concat([
    encodeTlvField(1, params.sellerName),
    encodeTlvField(2, params.vatNumber),
    encodeTlvField(3, params.timestampIso),
    encodeTlvField(4, params.totalWithVat.toFixed(2)),
    encodeTlvField(5, params.vatAmount.toFixed(2)),
  ]);
  return tlv.toString("base64");
}
