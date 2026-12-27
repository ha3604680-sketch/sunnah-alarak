import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/zatca_qr.dart';
import '../models/order_model.dart';
import '../models/store_settings_model.dart';

/// Generates and prints/shares a ZATCA-compliant Simplified Tax Invoice PDF
/// with embedded Base64 TLV QR code and Arabic Cairo typography.
class InvoicePdfService {
  static Future<void> printOrShareInvoice({
    required OrderModel order,
    required StoreSettingsModel settings,
    required bool isArabic,
  }) async {
    final regularFont = await PdfGoogleFonts.cairoRegular();
    final boldFont = await PdfGoogleFonts.cairoBold();

    final qrData = order.zatcaQrBase64.isNotEmpty
        ? order.zatcaQrBase64
        : ZatcaQrEncoder.encode(
            sellerName: AppConstants.brandNameAr,
            vatNumber: settings.vatNumber,
            timestamp: order.createdAt,
            totalWithVat: order.total,
            vatAmount: order.vatAmount,
          );

    final dateFmt = DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt);
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Header
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#114B32'),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            '${AppConstants.brandNameAr} | ${AppConstants.brandNameEn}',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 18,
                              color: PdfColors.white,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            isArabic
                                ? 'فاتورة ضريبية مبسطة'
                                : 'Simplified Tax Invoice',
                            style: pw.TextStyle(
                              color: PdfColor.fromHex('#E5D9B6'),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            order.orderNumber,
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 16,
                              color: PdfColor.fromHex('#C59B27'),
                            ),
                          ),
                          pw.Text(
                            dateFmt,
                            style: const pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),

                // Seller & Customer Info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            isArabic
                                ? 'الرقم الضريبي: ${settings.vatNumber}'
                                : 'VAT No: ${settings.vatNumber}',
                            style: pw.TextStyle(font: boldFont, fontSize: 11),
                          ),
                          pw.Text(
                            'WhatsApp: ${settings.adminWhatsapp}',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            'Email: ${settings.adminEmail}',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            isArabic
                                ? 'العميل: ${order.customerName}'
                                : 'Customer: ${order.customerName}',
                            style: pw.TextStyle(font: boldFont, fontSize: 11),
                          ),
                          pw.Text(
                            order.customerPhone,
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            '${order.address.city} - ${order.address.district}',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 16),

                // Items Table
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                    font: boldFont,
                    color: PdfColors.white,
                    fontSize: 11,
                  ),
                  headerDecoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#114B32'),
                  ),
                  cellStyle: const pw.TextStyle(fontSize: 10),
                  cellAlignment: pw.Alignment.center,
                  headers: isArabic
                      ? ['الصنف', 'الكمية', 'سعر الوحدة', 'الإجمالي']
                      : ['Item', 'Qty', 'Unit Price', 'Total'],
                  data: order.items
                      .map(
                        (item) => [
                          item.localizedName(isArabic),
                          item.quantity.toString(),
                          item.unitPrice.toStringAsFixed(2),
                          item.lineTotal.toStringAsFixed(2),
                        ],
                      )
                      .toList(),
                ),
                pw.SizedBox(height: 16),

                // Totals & ZATCA QR
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(),
                          data: qrData,
                          width: 115,
                          height: 115,
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'ZATCA E-Invoice QR',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ],
                    ),
                    pw.SizedBox(width: 24),
                    pw.Expanded(
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(12),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(
                            color: PdfColor.fromHex('#E5D9B6'),
                          ),
                          borderRadius: pw.BorderRadius.circular(8),
                        ),
                        child: pw.Column(
                          children: [
                            _summaryRow(
                              isArabic ? 'المجموع الفرعي' : 'Subtotal',
                              '${order.subtotal.toStringAsFixed(2)} SAR',
                              regularFont,
                            ),
                            if (order.discount > 0)
                              _summaryRow(
                                isArabic ? 'الخصم' : 'Discount',
                                '-${order.discount.toStringAsFixed(2)} SAR',
                                regularFont,
                              ),
                            _summaryRow(
                              isArabic ? 'رسوم التوصيل' : 'Delivery',
                              '${order.deliveryFee.toStringAsFixed(2)} SAR',
                              regularFont,
                            ),
                            if (order.codFee > 0)
                              _summaryRow(
                                isArabic ? 'رسوم الدفع عند الاستلام' : 'COD Fee',
                                '${order.codFee.toStringAsFixed(2)} SAR',
                                regularFont,
                              ),
                            _summaryRow(
                              isArabic
                                  ? 'ضريبة القيمة المضافة (${order.vatRate.toStringAsFixed(0)}%)'
                                  : 'VAT (${order.vatRate.toStringAsFixed(0)}%)',
                              '${order.vatAmount.toStringAsFixed(2)} SAR',
                              regularFont,
                            ),
                            pw.Divider(),
                            _summaryRow(
                              isArabic ? 'الإجمالي المستحق' : 'Total Due',
                              '${order.total.toStringAsFixed(2)} SAR',
                              boldFont,
                              isTotal: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'invoice_${order.orderNumber.replaceAll('#', '')}.pdf',
      onLayout: (format) async => doc.save(),
    );
  }

  static pw.Widget _summaryRow(
    String label,
    String value,
    pw.Font font, {
    bool isTotal = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(font: font, fontSize: isTotal ? 13 : 10),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: font,
              fontSize: isTotal ? 13 : 10,
              color: isTotal
                  ? PdfColor.fromHex('#114B32')
                  : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
