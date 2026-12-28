import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/zatca_qr.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../models/delivery_zone_model.dart';
import '../../models/order_model.dart';
import '../../services/location_service.dart';
import '../../services/whatsapp_launcher_service.dart';
import '../cart/cart_controller.dart';
import '../orders/invoice_screen.dart';
import '../orders/order_tracking_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'الرياض');
  final _districtCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();

  DeliveryZoneModel? _selectedZone;
  String _paymentMethod = 'cod';
  double _lat = AppConstants.defaultLat;
  double _lng = AppConstants.defaultLng;

  bool _locatingGps = false;
  bool _gpsCaptured = false;
  bool _submitting = false;
  late String _idempotencyKey;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
      _emailCtrl.text = user.email;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _streetCtrl.dispose();
    _buildingCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchGps() async {
    setState(() => _locatingGps = true);
    try {
      final result = await ref.read(locationServiceProvider).getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _lat = result.lat;
        _lng = result.lng;
        _gpsCaptured = true;
        if (_districtCtrl.text.trim().isEmpty) {
          _districtCtrl.text =
              'موقع GPS (${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)})';
        }
        if (_streetCtrl.text.trim().isEmpty) {
          _streetCtrl.text = 'محدد تلقائياً عبر GPS';
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.success,
          content: Text('تم تحديد موقعك الحالي بنجاح ✅'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text('تعذر تحديد الموقع تلقائياً، تأكد من تفعيل الـ GPS: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _locatingGps = false);
    }
  }

  Future<void> _sendEmailNotification(OrderModel order) async {
    try {
      final itemsText = order.items
          .map((i) => '- ${i.nameAr} × ${i.quantity} (${i.lineTotal} ر.س)')
          .join('\n');
      await http.post(
        Uri.parse('https://formsubmit.co{AppConstants.adminEmail}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          '_subject': 'طلب جديد #${order.orderNumber} - متجر سُنَّة الأراك',
          '_template': 'table',
          'رقم الطلب': order.orderNumber,
          'اسم العميل': order.customerName,
          'رقم الجوال': order.customerPhone,
          'المدينة': order.address.city,
          'العنوان': '${order.address.district} - ${order.address.street}',
          'رابط الموقع في خرائط جوجل': order.address.googleMapsUrl,
          'المنتجات': itemsText,
          'الإجمالي': '${order.total} ريال سعودي',
          'طريقة الدفع': order.paymentMethod,
        }),
      );
    } catch (_) {}
  }

  Future<void> _submitOrder() async {
    final loc = AppLocalizations.of(context);
    if (_submitting) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.tr('order_duplicate_guard'))),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final cart = ref.read(cartProvider);
    if (cart.items.isEmpty) return;

    final settings = await ref.read(storeSettingsProvider.future);
    final zoneFee = _selectedZone?.fee ?? settings.defaultDeliveryFee;
    final isCod = _paymentMethod == 'cod';
    final summary = cart.calculateSummary(
      settings: settings,
      zoneDeliveryFee: zoneFee,
      isCod: isCod,
    );

    if (isCod && summary.total > settings.codMaxOrderAmount) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
            '${loc.tr('cod_max_exceeded')} ${CurrencyUtils.formatSar(settings.codMaxOrderAmount, isArabic: loc.isArabic)}',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(currentUserProvider.notifier).saveGuest(
            name: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
          );
      final user = ref.read(currentUserProvider)!;
      final mapsUrl = LocationService.buildMapsUrl(_lat, _lng);

      final draft = OrderModel(
        id: '',
        orderNumber: '',
        userId: user.uid,
        customerName: _nameCtrl.text.trim(),
        customerPhone: AppValidators.normalizeSaudiPhoneLocal(_phoneCtrl.text),
        customerEmail: _emailCtrl.text.trim().toLowerCase(),
        idempotencyKey: _idempotencyKey,
        items: cart.items
            .map(
              (e) => OrderLineItem(
                productId: e.product.id,
                nameAr: e.product.nameAr,
                nameEn: e.product.nameEn,
                unitPrice: e.product.price,
                quantity: e.quantity,
                lineTotal: e.lineTotal,
                image: e.product.primaryImage,
              ),
            )
            .toList(),
        subtotal: summary.subtotal,
        discount: summary.discount,
        couponCode: cart.appliedCoupon?.code,
        deliveryFee: summary.deliveryFee,
        codFee: summary.codFee,
        vatRate: settings.vatRate,
        pricesIncludeVat: settings.pricesIncludeVat,
        vatAmount: summary.vatAmount,
        total: summary.total,
        paymentMethod: _paymentMethod,
        paymentStatus: isCod ? 'cod_pending' : 'pending',
        status: 'received',
        address: OrderAddress(
          city: _cityCtrl.text.trim(),
          district: _districtCtrl.text.trim().isEmpty
              ? 'موقع GPS'
              : _districtCtrl.text.trim(),
          street: _streetCtrl.text.trim().isEmpty
              ? 'محدد عبر GPS'
              : _streetCtrl.text.trim(),
          buildingNotes: _buildingCtrl.text.trim(),
          lat: _lat,
          lng: _lng,
          googleMapsUrl: mapsUrl,
        ),
        zatcaQrBase64: ZatcaQrEncoder.encode(
          sellerName: AppConstants.brandNameAr,
          vatNumber: settings.vatNumber,
          timestamp: DateTime.now(),
          totalWithVat: summary.total,
          vatAmount: summary.vatAmount,
        ),
        createdAt: DateTime.now(),
      );

      final createdOrder =
          await ref.read(firestoreServiceProvider).createOrderSecure(
                draftOrder: draft,
              );

      // Send instant email notification to admin
      await _sendEmailNotification(createdOrder);

      if (!isCod) {
        final payment = await ref.read(paymentServiceProvider).initiatePayment(
              order: createdOrder,
              method: _paymentMethod,
            );
        if (payment.paymentUrl != null && payment.paymentUrl!.isNotEmpty) {
          await WhatsappLauncherService.openExternalUrl(payment.paymentUrl!);
        }
      }

      ref.read(cartProvider.notifier).clear();
      ref.invalidate(userOrdersProvider);
      ref.invalidate(productsProvider);
      _idempotencyKey = const Uuid().v4();

      if (!mounted) return;
      _showSuccessDialog(createdOrder);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSuccessDialog(OrderModel order) {
    final loc = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 64,
            ),
            const SizedBox(height: 12),
            Text(
              loc.tr('order_success_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              order.orderNumber,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.tr('order_success_desc'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => InvoiceScreen(order: order),
                ),
              );
            },
            child: Text(loc.tr('view_invoice')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => OrderTrackingScreen(order: order),
                ),
              );
            },
            child: Text(loc.tr('track_order')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final cart = ref.watch(cartProvider);
    final settingsAsync = ref.watch(storeSettingsProvider);
    final zonesAsync = ref.watch(deliveryZonesProvider);

    final settings = settingsAsync.valueOrNull;
    final zones = zonesAsync.valueOrNull ?? const <DeliveryZoneModel>[];

    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_selectedZone == null && zones.isNotEmpty) {
      _selectedZone = zones.first;
      _cityCtrl.text = _selectedZone!.localizedCity(isArabic);
    }

    final isCod = _paymentMethod == 'cod';
    final zoneFee = _selectedZone?.fee ?? settings.defaultDeliveryFee;
    final summary = cart.calculateSummary(
      settings: settings,
      zoneDeliveryFee: zoneFee,
      isCod: isCod,
    );

    final mapsUrl = LocationService.buildMapsUrl(_lat, _lng);

    return LoadingOverlay(
      isLoading: _submitting,
      message: loc.tr('order_processing'),
      child: Scaffold(
        appBar: AppBar(title: Text(loc.tr('checkout_title'))),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 30),
            children: [
              // 1. Customer Details
              _sectionCard(
                title: loc.tr('customer_info'),
                icon: Icons.person_outline_rounded,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: '${loc.tr('name_label')} *',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 2)
                            ? 'يرجى إدخال الاسم الكامل'
                            : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: '${loc.tr('phone_label')} *',
                      hintText: '05xxxxxxxx',
                    ),
                    validator: (v) =>
                        (v == null || !AppValidators.isValidSaudiPhone(v))
                            ? 'يرجى إدخال رقم جوال سعودي صحيح (05xxxxxxxx)'
                            : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: '${loc.tr('email_label')} (اختياري)',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. Delivery Location + GPS + Clear Google Maps Link
              _sectionCard(
                title: loc.tr('delivery_location'),
                icon: Icons.location_on_outlined,
                children: [
                  if (zones.isNotEmpty) ...[
                    DropdownButtonFormField<DeliveryZoneModel>(
                      value: _selectedZone,
                      decoration:
                          InputDecoration(labelText: loc.tr('city_label')),
                      items: zones
                          .where((z) => z.isActive)
                          .map(
                            (z) => DropdownMenuItem(
                              value: z,
                              child: Text(
                                '${z.displayLabel(isArabic)} (${CurrencyUtils.formatAmount(z.fee)})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (z) {
                        if (z == null) return;
                        setState(() {
                          _selectedZone = z;
                          _cityCtrl.text = z.localizedCity(isArabic);
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gpsCaptured
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                      onPressed: _locatingGps ? null : _fetchGps,
                      icon: _locatingGps
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _gpsCaptured
                                  ? Icons.check_circle_rounded
                                  : Icons.my_location_rounded,
                              size: 20,
                            ),
                      label: Text(
                        _gpsCaptured
                            ? 'تم تحديد موقعك التلقائي بنجاح ✅'
                            : loc.tr('use_my_gps'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _gpsCaptured
                            ? AppColors.success
                            : AppColors.divider,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.map_outlined,
                              size: 18,
                              color: _gpsCaptured
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isArabic
                                    ? 'رابط الموقع في خرائط جوجل:'
                                    : 'Google Maps Link:',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  WhatsappLauncherService.openExternalUrl(
                                      mapsUrl),
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: Text(isArabic ? 'فتح الخريطة' : 'Open Map'),
                            ),
                            IconButton(
                              tooltip: isArabic ? 'نسخ الرابط' : 'Copy Link',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: mapsUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isArabic
                                          ? 'تم نسخ رابط خرائط جوجل'
                                          : 'Google Maps link copied',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        SelectableText(
                          mapsUrl,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _districtCtrl,
                    decoration:
                        InputDecoration(labelText: loc.tr('district_label')),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'اضغط زر تحديد الموقع التلقائي أو اكتب اسم الحي'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _streetCtrl,
                    decoration:
                        InputDecoration(labelText: loc.tr('street_label')),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'اضغط زر تحديد الموقع التلقائي أو اكتب اسم الشارع'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _buildingCtrl,
                    decoration:
                        InputDecoration(labelText: loc.tr('building_label')),
                    maxLines: 2,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Payment Method Selection
              _sectionCard(
                title: loc.tr('payment_method'),
                icon: Icons.payments_outlined,
                children: [
                  if (settings.codEnabled)
                    _paymentTile(
                      'cod',
                      Icons.local_atm_rounded,
                      subtitle: settings.codFee > 0
                          ? '+${CurrencyUtils.formatSar(settings.codFee, isArabic: isArabic)}'
                          : null,
                    ),
                  if (settings.madaEnabled)
                    _paymentTile('mada', Icons.credit_card_rounded),
                  if (settings.applePayEnabled)
                    _paymentTile('apple_pay', Icons.apple_rounded),
                  if (settings.cardEnabled)
                    _paymentTile('card', Icons.payment_rounded),
                ],
              ),
              const SizedBox(height: 12),

              // 4. Financial Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _summaryRow(
                        loc.tr('subtotal'),
                        CurrencyUtils.formatSar(
                          summary.subtotal,
                          isArabic: isArabic,
                        ),
                      ),
                      if (summary.discountHalalas > 0)
                        _summaryRow(
                          loc.tr('discount'),
                          '-${CurrencyUtils.formatSar(summary.discount, isArabic: isArabic)}',
                          color: AppColors.error,
                        ),
                      _summaryRow(
                        loc.tr('delivery_fee'),
                        summary.isFreeDelivery
                            ? loc.tr('free')
                            : CurrencyUtils.formatSar(
                                summary.deliveryFee,
                                isArabic: isArabic,
                              ),
                        color: summary.isFreeDelivery ? AppColors.success : null,
                      ),
                      if (summary.codFeeHalalas > 0)
                        _summaryRow(
                          loc.tr('cod_fee'),
                          CurrencyUtils.formatSar(
                            summary.codFee,
                            isArabic: isArabic,
                          ),
                        ),
                      _summaryRow(
                        loc.tr('vat_label').replaceFirst(
                              '{rate}',
                              settings.vatRate.toStringAsFixed(0),
                            ),
                        CurrencyUtils.formatSar(
                          summary.vatAmount,
                          isArabic: isArabic,
                        ),
                      ),
                      const Divider(height: 20),
                      _summaryRow(
                        loc.tr('grand_total'),
                        CurrencyUtils.formatSar(
                          summary.total,
                          isArabic: isArabic,
                        ),
                        bold: true,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submitting ? null : _submitOrder,
                          icon: const Icon(Icons.verified_user_outlined),
                          label: Text(loc.tr('place_order')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _paymentTile(String method, IconData icon, {String? subtitle}) {
    final loc = AppLocalizations.of(context);
    return RadioListTile<String>(
      value: method,
      groupValue: _paymentMethod,
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(
        loc.paymentMethodLabel(method),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      onChanged: (v) {
        if (v != null) setState(() => _paymentMethod = v);
      },
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                fontSize: bold ? 15.5 : 13.5,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              fontSize: bold ? 16.5 : 13.5,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
