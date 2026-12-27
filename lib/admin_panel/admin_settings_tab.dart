import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../models/delivery_zone_model.dart';
import '../services/seed_data.dart';

class AdminSettingsTab extends ConsumerStatefulWidget {
  const AdminSettingsTab({super.key});

  @override
  ConsumerState<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends ConsumerState<AdminSettingsTab> {
  final _vatRateCtrl = TextEditingController();
  final _vatNumberCtrl = TextEditingController();
  final _defaultDelivCtrl = TextEditingController();
  final _freeDelivCtrl = TextEditingController();
  final _codFeeCtrl = TextEditingController();
  final _codMaxCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _minVerCtrl = TextEditingController();
  final _aboutArCtrl = TextEditingController();
  final _returnsArCtrl = TextEditingController();

  bool _pricesIncludeVat = true;
  bool _madaEnabled = true;
  bool _applePayEnabled = true;
  bool _cardEnabled = true;
  bool _codEnabled = true;
  bool _forceUpdate = false;
  bool _loaded = false;
  bool _saving = false;

  void _populate() {
    if (_loaded) return;
    final s =
        ref.read(storeSettingsProvider).valueOrNull ?? SeedData.defaultSettings;
    _vatRateCtrl.text = s.vatRate.toStringAsFixed(0);
    _vatNumberCtrl.text = s.vatNumber;
    _defaultDelivCtrl.text = s.defaultDeliveryFee.toStringAsFixed(2);
    _freeDelivCtrl.text = s.freeDeliveryThreshold.toStringAsFixed(2);
    _codFeeCtrl.text = s.codFee.toStringAsFixed(2);
    _codMaxCtrl.text = s.codMaxOrderAmount.toStringAsFixed(2);
    _whatsappCtrl.text = s.adminWhatsapp;
    _emailCtrl.text = s.adminEmail;
    _minVerCtrl.text = s.minAppVersion;
    _aboutArCtrl.text = s.aboutAr;
    _returnsArCtrl.text = s.returnsAr;
    _pricesIncludeVat = s.pricesIncludeVat;
    _madaEnabled = s.madaEnabled;
    _applePayEnabled = s.applePayEnabled;
    _cardEnabled = s.cardEnabled;
    _codEnabled = s.codEnabled;
    _forceUpdate = s.forceUpdate;
    _loaded = true;
  }

  @override
  void dispose() {
    _vatRateCtrl.dispose();
    _vatNumberCtrl.dispose();
    _defaultDelivCtrl.dispose();
    _freeDelivCtrl.dispose();
    _codFeeCtrl.dispose();
    _codMaxCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _minVerCtrl.dispose();
    _aboutArCtrl.dispose();
    _returnsArCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final current =
        ref.read(storeSettingsProvider).valueOrNull ?? SeedData.defaultSettings;
    final updated = current.copyWith(
      vatRate: double.tryParse(_vatRateCtrl.text) ?? 15.0,
      vatNumber: _vatNumberCtrl.text.trim(),
      pricesIncludeVat: _pricesIncludeVat,
      defaultDeliveryFee: double.tryParse(_defaultDelivCtrl.text) ?? 15.0,
      freeDeliveryThreshold: double.tryParse(_freeDelivCtrl.text) ?? 100.0,
      codFee: double.tryParse(_codFeeCtrl.text) ?? 10.0,
      codMaxOrderAmount: double.tryParse(_codMaxCtrl.text) ?? 500.0,
      madaEnabled: _madaEnabled,
      applePayEnabled: _applePayEnabled,
      cardEnabled: _cardEnabled,
      codEnabled: _codEnabled,
      adminWhatsapp: _whatsappCtrl.text.trim(),
      adminEmail: _emailCtrl.text.trim(),
      minAppVersion: _minVerCtrl.text.trim(),
      forceUpdate: _forceUpdate,
      aboutAr: _aboutArCtrl.text.trim(),
      returnsAr: _returnsArCtrl.text.trim(),
    );
    await ref.read(storeSettingsProvider.notifier).updateSettings(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.success,
        content: Text(AppLocalizations.of(context).tr('save')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _populate();
    final loc = AppLocalizations.of(context);
    final zones = ref.watch(deliveryZonesProvider).valueOrNull ?? [];

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.isArabic ? 'الضريبة والتوصيل' : 'VAT & Delivery',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _vatNumberCtrl,
                  decoration: InputDecoration(labelText: loc.tr('vat_number')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _vatRateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'نسبة الضريبة (%)'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr('vat_included_note')),
                  value: _pricesIncludeVat,
                  onChanged: (v) => setState(() => _pricesIncludeVat = v),
                ),
                TextField(
                  controller: _defaultDelivCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'سعر التوصيل الافتراضي (ر.س)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _freeDelivCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'حد التوصيل المجاني (ر.س)',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Payment Methods
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.tr('payment_method'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 15.5,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr('pay_mada')),
                  value: _madaEnabled,
                  onChanged: (v) => setState(() => _madaEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr('pay_apple_pay')),
                  value: _applePayEnabled,
                  onChanged: (v) => setState(() => _applePayEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr('pay_card')),
                  value: _cardEnabled,
                  onChanged: (v) => setState(() => _cardEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr('pay_cod')),
                  value: _codEnabled,
                  onChanged: (v) => setState(() => _codEnabled = v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codFeeCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: loc.tr('cod_fee'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _codMaxCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'الحد الأقصى COD',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Official Contact & Force Update
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.tr('contact_support'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _whatsappCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رقم واتساب الإدارة',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'بريد استقبال الطلبات',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _minVerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الحد الأدنى لإصدار التطبيق',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تفعيل التحديث الإجباري'),
                  value: _forceUpdate,
                  onChanged: (v) => setState(() => _forceUpdate = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _aboutArCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'من نحن (عربي)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _returnsArCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'سياسة الاستبدال والاسترجاع',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Delivery Zones Snapshot + Editable Fees
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.isArabic ? 'المدن ورسوم التوصيل (اضغط للتعديل)' : 'Delivery Zones',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        fontSize: 15.5,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _zoneDialog(context),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(loc.tr('add')),
                    ),
                  ],
                ),
                ...zones.map(
                  (z) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(z.displayLabel(loc.isArabic)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${z.fee.toStringAsFixed(2)} SAR',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, size: 20, color: AppColors.primary),
                          onPressed: () => _zoneDialog(context, existing: z),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        ElevatedButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_rounded),
          label: Text(loc.tr('save')),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Future<void> _zoneDialog(BuildContext context, {DeliveryZoneModel? existing}) async {
    final cityAr = TextEditingController(text: existing?.cityAr ?? '');
    final cityEn = TextEditingController(text: existing?.cityEn ?? '');
    final districtAr = TextEditingController(text: existing?.districtAr ?? '');
    final fee = TextEditingController(text: existing != null ? existing.fee.toString() : '15');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'إضافة مدينة / شركة شحن' : 'تعديل المدينة وسعر التوصيل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cityAr,
              decoration: const InputDecoration(labelText: 'المدينة / شركة الشحن (عربي)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: cityEn,
              decoration: const InputDecoration(labelText: 'City / Carrier (EN)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: districtAr,
              decoration: const InputDecoration(labelText: 'الحي / الوصف'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: fee,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'رسوم التوصيل (ر.س)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(firestoreServiceProvider).saveDeliveryZone(
                    DeliveryZoneModel(
                      id: existing?.id ?? '',
                      cityAr: cityAr.text.trim(),
                      cityEn: cityEn.text.trim(),
                      districtAr: districtAr.text.trim(),
                      districtEn: districtAr.text.trim(),
                      fee: double.tryParse(fee.text.trim()) ?? 0,
                    ),
                  );
              ref.invalidate(deliveryZonesProvider);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
