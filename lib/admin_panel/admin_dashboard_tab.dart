import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/currency_utils.dart';
import '../services/firebase_service.dart';

class AdminDashboardTab extends ConsumerWidget {
  const AdminDashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final ordersAsync = ref.watch(adminOrdersProvider);
    final productsAsync = ref.watch(adminProductsProvider);

    final orders = ordersAsync.valueOrNull ?? [];
    final products = productsAsync.valueOrNull ?? [];

    final now = DateTime.now();
    final todaySales = orders
        .where((o) =>
            o.status != 'cancelled' &&
            o.createdAt.year == now.year &&
            o.createdAt.month == now.month &&
            o.createdAt.day == now.day)
        .fold<double>(0, (s, o) => s + o.total);
    final monthSales = orders
        .where((o) =>
            o.status != 'cancelled' &&
            o.createdAt.year == now.year &&
            o.createdAt.month == now.month)
        .fold<double>(0, (s, o) => s + o.total);
    final newOrdersCount = orders.where((o) => o.status == 'received').length;

    final topProducts = List.of(products)
      ..sort((a, b) => b.soldCount.compareTo(a.soldCount));
    final lowStock = products.where((p) => p.stock <= 5).toList();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminOrdersProvider);
        ref.invalidate(adminProductsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // KPI Cards Grid
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _kpiCard(
                context,
                isArabic ? 'مبيعات اليوم' : 'Today Sales',
                CurrencyUtils.formatSar(todaySales, isArabic: isArabic),
                Icons.today_rounded,
                AppColors.primary,
              ),
              _kpiCard(
                context,
                isArabic ? 'مبيعات الشهر' : 'Monthly Sales',
                CurrencyUtils.formatSar(monthSales, isArabic: isArabic),
                Icons.calendar_month_rounded,
                AppColors.accent,
              ),
              _kpiCard(
                context,
                isArabic ? 'طلبات جديدة' : 'New Orders',
                '$newOrdersCount',
                Icons.notifications_active_rounded,
                AppColors.success,
              ),
              _kpiCard(
                context,
                isArabic ? 'مخزون منخفض' : 'Low Stock Alerts',
                '${lowStock.length}',
                Icons.warning_amber_rounded,
                AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (FirebaseService.isInitialized && products.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await ref.read(firestoreServiceProvider).seedInitialData();
                  ref.invalidate(adminProductsProvider);
                  ref.invalidate(productsProvider);
                  ref.invalidate(bannersProvider);
                },
                icon: const Icon(Icons.cloud_upload_rounded),
                label: Text(loc.tr('seed_sample_data')),
              ),
            ),

          // Low Stock Alert Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isArabic
                            ? 'منتجات أوشك مخزونها على النفاد (≤ 5)'
                            : 'Low Stock Products (≤ 5)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  if (lowStock.isEmpty)
                    Text(
                      isArabic
                          ? 'جميع المنتجات متوفرة بكمية جيدة.'
                          : 'All products are well stocked.',
                      style: const TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    ...lowStock.map(
                      (p) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.localizedName(isArabic)),
                        trailing: Chip(
                          backgroundColor: p.stock == 0
                              ? AppColors.errorSoft
                              : AppColors.warningSoft,
                          label: Text(
                            '${p.stock}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: p.stock == 0
                                  ? AppColors.error
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Best Selling Products Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isArabic ? 'الأكثر مبيعاً' : 'Top Selling Products',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  ...topProducts.take(5).map(
                        (p) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(p.localizedName(isArabic)),
                          trailing: Text(
                            '${p.soldCount} ${isArabic ? 'مبيع' : 'sold'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final width = (MediaQuery.sizeOf(context).width - 44) / 2;
    return SizedBox(
      width: width.clamp(150.0, 260.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
