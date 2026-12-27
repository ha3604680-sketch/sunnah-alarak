import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/zatca_qr.dart';
import '../../models/order_model.dart';
import '../../services/invoice_pdf_service.dart';
import '../../services/seed_data.dart';

/// On-screen Simplified Tax Invoice (ZATCA compliant Base64 TLV QR) + PDF print/share.
class InvoiceScreen extends ConsumerWidget {
  final OrderModel order;

  const InvoiceScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final settings =
        ref.watch(storeSettingsProvider).valueOrNull ?? SeedData.defaultSettings;

    final qrData = order.zatcaQrBase64.isNotEmpty
        ? order.zatcaQrBase64
        : ZatcaQrEncoder.encode(
            sellerName: AppConstants.brandNameAr,
            vatNumber: settings.vatNumber,
            timestamp: order.createdAt,
            totalWithVat: order.total,
            vatAmount: order.vatAmount,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('invoice_title')),
        actions: [
          IconButton(
            tooltip: loc.tr('print_pdf'),
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => InvoicePdfService.printOrShareInvoice(
              order: order,
              settings: settings,
              isArabic: isArabic,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Center(
                  child: Column(
                    children: [
                      Text(
                        '${AppConstants.brandNameAr} | ${AppConstants.brandNameEn}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.tr('invoice_title'),
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${loc.tr('vat_number')}: ${settings.vatNumber}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                _metaRow(loc.tr('order_number'), order.orderNumber),
                _metaRow(
                  loc.tr('order_date'),
                  DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt),
                ),
                _metaRow(loc.tr('name_label'), order.customerName),
                _metaRow(loc.tr('phone_label'), order.customerPhone),
                const Divider(height: 24),

                // Items Table
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(1.6),
                  },
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                      ),
                      children: [
                        _cell(loc.tr('item'), bold: true),
                        _cell(loc.tr('qty'), bold: true, center: true),
                        _cell(loc.tr('price'), bold: true, center: true),
                        _cell(loc.tr('total'), bold: true, center: true),
                      ],
                    ),
                    ...order.items.map(
                      (item) => TableRow(
                        children: [
                          _cell(item.localizedName(isArabic)),
                          _cell('${item.quantity}', center: true),
                          _cell(
                            CurrencyUtils.formatAmount(item.unitPrice),
                            center: true,
                          ),
                          _cell(
                            CurrencyUtils.formatAmount(item.lineTotal),
                            center: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),

                _metaRow(
                  loc.tr('subtotal'),
                  CurrencyUtils.formatSar(order.subtotal, isArabic: isArabic),
                ),
                if (order.discount > 0)
                  _metaRow(
                    loc.tr('discount'),
                    '-${CurrencyUtils.formatSar(order.discount, isArabic: isArabic)}',
                  ),
                _metaRow(
                  loc.tr('delivery_fee'),
                  CurrencyUtils.formatSar(
                    order.deliveryFee,
                    isArabic: isArabic,
                  ),
                ),
                if (order.codFee > 0)
                  _metaRow(
                    loc.tr('cod_fee'),
                    CurrencyUtils.formatSar(order.codFee, isArabic: isArabic),
                  ),
                _metaRow(
                  loc.tr('vat_label').replaceFirst(
                        '{rate}',
                        order.vatRate.toStringAsFixed(0),
                      ),
                  CurrencyUtils.formatSar(order.vatAmount, isArabic: isArabic),
                ),
                const Divider(height: 16),
                _metaRow(
                  loc.tr('grand_total'),
                  CurrencyUtils.formatSar(order.total, isArabic: isArabic),
                  bold: true,
                ),
                const SizedBox(height: 22),

                // ZATCA Base64 TLV QR Code
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.goldBorder),
                        ),
                        child: QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 168,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.tr('zatca_note'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => InvoicePdfService.printOrShareInvoice(
                    order: order,
                    settings: settings,
                    isArabic: isArabic,
                  ),
                  icon: const Icon(Icons.print_rounded),
                  label: Text(loc.tr('print_pdf')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(String text, {bool bold = false, bool center = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontSize: 12,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              color: bold ? AppColors.primary : AppColors.textPrimary,
              fontSize: bold ? 16 : 13.5,
            ),
          ),
        ],
      ),
    );
  }
}
