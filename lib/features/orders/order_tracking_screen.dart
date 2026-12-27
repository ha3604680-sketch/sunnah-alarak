import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/order_model.dart';
import '../../services/whatsapp_launcher_service.dart';
import 'invoice_screen.dart';

class OrderTrackingScreen extends ConsumerWidget {
  final OrderModel order;

  const OrderTrackingScreen({super.key, required this.order});

  static const _steps = [
    'received',
    'preparing',
    'out_for_delivery',
    'delivered',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final settings = ref.watch(storeSettingsProvider).valueOrNull;
    final isCancelled = order.status == 'cancelled';
    final currentIdx = _steps.indexOf(order.status);

    return Scaffold(
      appBar: AppBar(title: Text('${loc.tr('order_number')} ${order.orderNumber}')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Visual 4-step Status Tracker
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isCancelled
                  ? Row(
                      children: [
                        const Icon(
                          Icons.cancel_rounded,
                          color: AppColors.error,
                          size: 36,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          loc.tr('status_cancelled'),
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: List.generate(_steps.length, (i) {
                        final done = currentIdx >= i;
                        final active = currentIdx == i;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: done
                                        ? AppColors.primary
                                        : AppColors.background,
                                    border: Border.all(
                                      color: done
                                          ? AppColors.accent
                                          : AppColors.goldBorder,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    done
                                        ? Icons.check_rounded
                                        : Icons.circle_outlined,
                                    size: 16,
                                    color: done
                                        ? Colors.white
                                        : AppColors.textMuted,
                                  ),
                                ),
                                if (i < _steps.length - 1)
                                  Container(
                                    width: 2.5,
                                    height: 28,
                                    color: currentIdx > i
                                        ? AppColors.primary
                                        : AppColors.goldBorder,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${i + 1}. ${loc.orderStatusLabel(_steps[i])}',
                                  style: TextStyle(
                                    fontWeight: active
                                        ? FontWeight.w800
                                        : (done
                                            ? FontWeight.w700
                                            : FontWeight.w500),
                                    color: done
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Order Details Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${order.address.city} - ${order.address.district} - ${order.address.street}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Divider(height: 20),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.localizedName(isArabic)} ×${item.quantity}',
                            ),
                          ),
                          Text(
                            CurrencyUtils.formatSar(
                              item.lineTotal,
                              isArabic: isArabic,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.tr('grand_total'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ),
                      ),
                      Text(
                        CurrencyUtils.formatSar(
                          order.total,
                          isArabic: isArabic,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InvoiceScreen(order: order),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded),
            label: Text(loc.tr('view_invoice')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              final phone = settings?.adminWhatsapp ?? '0511595902';
              WhatsappLauncherService.openChat(
                phone: phone,
                message: 'استفسار بخصوص الطلب رقم ${order.orderNumber}',
              );
            },
            icon: const Icon(Icons.chat_outlined),
            label: Text(loc.tr('contact_whatsapp')),
          ),
        ],
      ),
    );
  }
}
