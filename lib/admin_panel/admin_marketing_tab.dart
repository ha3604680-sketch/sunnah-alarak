import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../models/banner_model.dart';
import '../models/coupon_model.dart';

class AdminMarketingTab extends ConsumerStatefulWidget {
  const AdminMarketingTab({super.key});

  @override
  ConsumerState<AdminMarketingTab> createState() => _AdminMarketingTabState();
}

class _AdminMarketingTabState extends ConsumerState<AdminMarketingTab> {
  List<CouponModel> _coupons = [];
  bool _loadingCoupons = true;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    setState(() => _loadingCoupons = true);
    final list = await ref.read(firestoreServiceProvider).fetchAllCoupons();
    if (!mounted) return;
    setState(() {
      _coupons = list;
      _loadingCoupons = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final bannersAsync = ref.watch(adminBannersProvider);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Banners Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic ? 'البانرات الإعلانية' : 'Home Banners',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            TextButton.icon(
              onPressed: () => _addBannerDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(loc.tr('add')),
            ),
          ],
        ),
        bannersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(e.toString()),
          data: (banners) => Column(
            children: banners
                .map(
                  (b) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        title: Text(b.localizedTitle(isArabic)),
                        subtitle: Text(
                          '${b.targetType}: ${b.targetValue} • #${b.sortOrder}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.error,
                          ),
                          onPressed: () async {
                            await ref
                                .read(firestoreServiceProvider)
                                .deleteBanner(b.id);
                            ref.invalidate(adminBannersProvider);
                            ref.invalidate(bannersProvider);
                          },
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 18),

        // Coupons Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic ? 'كوبونات الخصم' : 'Promo Coupons',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            TextButton.icon(
              onPressed: () => _addCouponDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(loc.tr('add')),
            ),
          ],
        ),
        if (_loadingCoupons)
          const Center(child: CircularProgressIndicator())
        else
          ..._coupons.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.confirmation_number_outlined,
                    color: AppColors.accent,
                  ),
                  title: Text(
                    '${c.code} (${c.type == CouponType.percent ? '${c.value.toStringAsFixed(0)}%' : '${c.value.toStringAsFixed(2)} SAR'})',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Min: ${c.minOrderAmount.toStringAsFixed(0)} | Used: ${c.usedCount}/${c.maxUses} | Exp: ${DateFormat('yyyy-MM-dd').format(c.expiresAt)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                    onPressed: () async {
                      await ref
                          .read(firestoreServiceProvider)
                          .deleteCoupon(c.code);
                      _loadCoupons();
                    },
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _addBannerDialog(BuildContext context) async {
    final titleAr = TextEditingController();
    final titleEn = TextEditingController();
    final img = TextEditingController();
    final order = TextEditingController(text: '0');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة بانر / Add Banner'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleAr,
                decoration: const InputDecoration(labelText: 'العنوان بالعربية'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleEn,
                decoration: const InputDecoration(labelText: 'Title (EN)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: img,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: order,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Sort Order'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(firestoreServiceProvider).saveBanner(
                    BannerModel(
                      id: '',
                      imageUrl: img.text.trim(),
                      titleAr: titleAr.text.trim(),
                      titleEn: titleEn.text.trim(),
                      sortOrder: int.tryParse(order.text) ?? 0,
                    ),
                  );
              ref.invalidate(adminBannersProvider);
              ref.invalidate(bannersProvider);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCouponDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    final valCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '50');
    final maxCtrl = TextEditingController(text: '200');
    CouponType type = CouponType.percent;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('كوبون جديد / New Coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'كود الكوبون'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<CouponType>(
                  value: type,
                  items: const [
                    DropdownMenuItem(
                      value: CouponType.percent,
                      child: Text('نسبة مئوية (%)'),
                    ),
                    DropdownMenuItem(
                      value: CouponType.fixed,
                      child: Text('مبلغ ثابت (ر.س)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setS(() => type = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: valCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'قيمة الخصم'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'الحد الأدنى للطلب'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'الحد الأقصى للاستخدام'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(firestoreServiceProvider).saveCoupon(
                      CouponModel(
                        code: codeCtrl.text.trim().toUpperCase(),
                        type: type,
                        value: double.tryParse(valCtrl.text) ?? 0,
                        minOrderAmount: double.tryParse(minCtrl.text) ?? 0,
                        maxUses: int.tryParse(maxCtrl.text) ?? 100,
                        expiresAt: DateTime.now().add(const Duration(days: 90)),
                      ),
                    );
                await _loadCoupons();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
