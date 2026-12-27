import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/currency_utils.dart';
import '../features/orders/invoice_screen.dart';
import '../services/whatsapp_launcher_service.dart';

class AdminOrdersTab extends ConsumerStatefulWidget {
  const AdminOrdersTab({super.key});

  @override
  ConsumerState<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends ConsumerState<AdminOrdersTab> {
  String _statusFilter = 'all';
  String _search = '';

  static const _statuses = [
    'all',
    'received',
    'preparing',
    'out_for_delivery',
    'delivered',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final ordersAsync = ref.watch(adminOrdersProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: TextField(
            decoration: InputDecoration(
              hintText: isArabic
                  ? 'بحث برقم الطلب (#SA-1001) أو الجوال...'
                  : 'Search by order # or customer phone...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: _statuses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final s = _statuses[i];
              return ChoiceChip(
                selected: _statusFilter == s,
                label: Text(
                  s == 'all' ? loc.tr('cat_all') : loc.orderStatusLabel(s),
                ),
                onSelected: (_) => setState(() => _statusFilter = s),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ordersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (orders) {
              final filtered = orders.where((o) {
                final matchStatus =
                    _statusFilter == 'all' || o.status == _statusFilter;
                final matchSearch = _search.isEmpty ||
                    o.orderNumber.toLowerCase().contains(_search) ||
                    o.customerPhone.toLowerCase().contains(_search) ||
                    o.customerName.toLowerCase().contains(_search);
                return matchStatus && matchSearch;
              }).toList();

              if (filtered.isEmpty) {
                return Center(child: Text(loc.tr('no_orders')));
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(adminOrdersProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final o = filtered[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${o.orderNumber} • ${o.customerName}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  CurrencyUtils.formatSar(
                                    o.total,
                                    isArabic: isArabic,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${o.customerPhone} • ${o.address.city} - ${o.address.district}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                DropdownButton<String>(
                                  value: o.status,
                                  underline: const SizedBox.shrink(),
                                  items: _statuses
                                      .where((s) => s != 'all')
                                      .map(
                                        (s) => DropdownMenuItem(
                                          value: s,
                                          child: Text(loc.orderStatusLabel(s)),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (next) async {
                                    if (next == null) return;
                                    await ref
                                        .read(firestoreServiceProvider)
                                        .updateOrderStatus(o.id, next);
                                    ref.invalidate(adminOrdersProvider);
                                    ref.invalidate(adminProductsProvider);
                                  },
                                ),
                                IconButton(
                                  tooltip: loc.tr('view_invoice'),
                                  icon: const Icon(Icons.picture_as_pdf_rounded),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => InvoiceScreen(order: o),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'WhatsApp',
                                  icon: const Icon(
                                    Icons.chat_rounded,
                                    color: AppColors.success,
                                  ),
                                  onPressed: () =>
                                      WhatsappLauncherService.openChat(
                                    phone: o.customerPhone,
                                    message:
                                        'مرحباً ${o.customerName}، تحديث بخصوص طلبك رقم ${o.orderNumber} من متجر سُنَّة الأراك.',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
