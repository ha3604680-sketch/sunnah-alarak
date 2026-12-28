import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/currency_utils.dart';
import '../features/orders/invoice_screen.dart';
import '../models/order_model.dart';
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

  static const Map<String, String> _shippingCompaniesAr = {
    'none': 'بدون شركة شحن',
    'smsa': 'سمسا (SMSA)',
    'aramex': 'أرامكس (Aramex)',
    'redbox': 'ريدبوكس (RedBox)',
    'naqel': 'ناقل إكسبريس (Naqel)',
    'jt': 'جي آند تي (J&T)',
    'private_courier': 'مندوب توصيل خاص',
  };

  Future<void> _openShippingDialog(OrderModel order, bool isArabic) async {
    String selectedCompany =
        (order.shippingCompany != null && order.shippingCompany!.isNotEmpty)
            ? order.shippingCompany!
            : 'smsa';
    final trackingCtrl =
        TextEditingController(text: order.trackingNumber ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            isArabic
                ? 'شركة الشحن ورقم التتبع (${order.orderNumber})'
                : 'Shipping & Tracking (${order.orderNumber})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _shippingCompaniesAr.containsKey(selectedCompany)
                    ? selectedCompany
                    : 'smsa',
                decoration: InputDecoration(
                  labelText: isArabic ? 'شركة الشحن' : 'Shipping Company',
                ),
                items: _shippingCompaniesAr.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedCompany = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: trackingCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText:
                      isArabic ? 'رقم البوليصة / التتبع' : 'Tracking Number',
                  hintText: 'مثال: 2901847261',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(firestoreServiceProvider).updateOrderShipping(
                      orderId: order.id,
                      shippingCompany: selectedCompany,
                      trackingNumber: trackingCtrl.text.trim(),
                    );
                ref.invalidate(adminOrdersProvider);
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.success,
                      content: Text(
                        isArabic
                            ? 'تم حفظ بيانات الشحن والتتبع بنجاح ✅'
                            : 'Shipping details saved ✅',
                      ),
                    ),
                  );
                }
              },
              child: Text(isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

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
                    final companyLabel = o.shippingCompany != null &&
                            o.shippingCompany!.isNotEmpty &&
                            o.shippingCompany != 'none'
                        ? (_shippingCompaniesAr[o.shippingCompany!] ??
                            o.shippingCompany!)
                        : null;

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
                            if (companyLabel != null ||
                                (o.trackingNumber != null &&
                                    o.trackingNumber!.isNotEmpty)) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '🚚 ${companyLabel ?? ''} ${o.trackingNumber != null && o.trackingNumber!.isNotEmpty ? '• رقم التتبع: ${o.trackingNumber}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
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
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _openShippingDialog(o, isArabic),
                                  icon: const Icon(
                                    Icons.local_shipping_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isArabic ? 'الشحن والتتبع' : 'Shipping',
                                  ),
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
                                  onPressed: () {
                                    final trackingInfo = (o.trackingNumber !=
                                                null &&
                                            o.trackingNumber!.isNotEmpty)
                                        ? '\nشركة الشحن: ${companyLabel ?? ''}\nرقم التتبع: ${o.trackingNumber}'
                                        : '';
                                    WhatsappLauncherService.openChat(
                                      phone: o.customerPhone,
                                      message:
                                          'مرحباً ${o.customerName}، تحديث بخصوص طلبك رقم ${o.orderNumber} من متجر سُنَّة الأراك.$trackingInfo',
                                    );
                                  },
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
