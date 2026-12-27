import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/order_model.dart';
import '../cart/cart_controller.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final ordersAsync = ref.watch(userOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('orders_title'))),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userOrdersProvider),
        child: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
          data: (orders) {
            if (orders.isEmpty) {
              return ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            size: 56,
                            color: AppColors.goldBorder,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            loc.tr('no_orders'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final order = orders[idx];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingScreen(order: order),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.orderNumber,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                              _statusChip(loc, order.status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('yyyy-MM-dd • HH:mm')
                                .format(order.createdAt),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            order.items
                                .map((e) =>
                                    '${e.localizedName(isArabic)} ×${e.quantity}')
                                .join(' • '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                CurrencyUtils.formatSar(
                                  order.total,
                                  isArabic: isArabic,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.primary,
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _reorder(context, ref, order),
                                icon: const Icon(Icons.replay_rounded, size: 17),
                                label: Text(loc.tr('reorder')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _reorder(BuildContext context, WidgetRef ref, OrderModel order) {
    final products = ref.read(productsProvider).valueOrNull ?? [];
    int added = 0;
    for (final line in order.items) {
      final matches = products.where((p) => p.id == line.productId);
      if (matches.isNotEmpty && !matches.first.isOutOfStock) {
        if (ref
            .read(cartProvider.notifier)
            .addProduct(matches.first, qty: line.quantity)) {
          added++;
        }
      }
    }
    ref.read(navIndexProvider.notifier).state = 1;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added > 0
              ? AppLocalizations.of(context).tr('added_to_cart')
              : AppLocalizations.of(context).tr('out_of_stock'),
        ),
      ),
    );
  }

  Widget _statusChip(AppLocalizations loc, String status) {
    final color = switch (status) {
      'delivered' => AppColors.success,
      'cancelled' => AppColors.error,
      'out_for_delivery' => AppColors.accent,
      _ => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        loc.orderStatusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
