import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/widgets/app_network_image.dart';
import '../checkout/checkout_screen.dart';
import 'cart_controller.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();
  bool _applyingPromo = false;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    final code = _promoCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _applyingPromo = true);
    final err = await ref.read(cartProvider.notifier).applyCoupon(code);
    if (!mounted) return;
    setState(() => _applyingPromo = false);
    final loc = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: err == null ? AppColors.success : AppColors.error,
        content: Text(
          err == null ? loc.tr('promo_applied') : loc.tr(err),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final cart = ref.watch(cartProvider);
    final settingsAsync = ref.watch(storeSettingsProvider);
    final settings = settingsAsync.valueOrNull;

    if (cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.tr('cart_title'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.goldBorder),
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  loc.tr('cart_empty'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(navIndexProvider.notifier).state = 0,
                  child: Text(loc.tr('start_shopping')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final summary = cart.calculateSummary(
      settings: settings,
      zoneDeliveryFee: settings.defaultDeliveryFee,
      isCod: false,
    );

    final freeBannerText = summary.isFreeDelivery
        ? loc.tr('free_delivery_unlocked')
        : loc.tr('free_delivery_remaining').replaceFirst(
              '{amount}',
              CurrencyUtils.formatSar(
                summary.freeDeliveryRemaining,
                isArabic: isArabic,
              ),
            );

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('cart_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
        children: [
          // Free Delivery Progress Card
          Card(
            color: summary.isFreeDelivery
                ? AppColors.successSoft
                : AppColors.accentSoft,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        summary.isFreeDelivery
                            ? Icons.local_shipping_rounded
                            : Icons.discount_outlined,
                        color: summary.isFreeDelivery
                            ? AppColors.success
                            : AppColors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          freeBannerText,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: summary.isFreeDelivery
                                ? AppColors.success
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: summary.freeDeliveryProgress,
                      minHeight: 7,
                      backgroundColor: AppColors.surface,
                      color: summary.isFreeDelivery
                          ? AppColors.success
                          : AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Cart Items
          ...cart.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      AppNetworkImage(
                        imageUrl: item.product.primaryImage,
                        width: 74,
                        height: 74,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.localizedName(isArabic),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyUtils.formatSar(
                                item.lineTotal,
                                isArabic: isArabic,
                              ),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _qtyBtn(
                                  Icons.remove_rounded,
                                  () => ref
                                      .read(cartProvider.notifier)
                                      .updateQuantity(
                                        item.product.id,
                                        item.quantity - 1,
                                      ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    '${item.quantity}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                _qtyBtn(
                                  Icons.add_rounded,
                                  item.quantity < item.product.stock
                                      ? () => ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                            item.product.id,
                                            item.quantity + 1,
                                          )
                                      : null,
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: loc.tr('delete'),
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .removeItem(item.product.id),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 6),

          // Promo Code Box (Single coupon strictly enforced)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: loc.tr('promo_hint'),
                            prefixIcon:
                                const Icon(Icons.confirmation_number_outlined),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _applyingPromo ? null : _applyPromo,
                        child: _applyingPromo
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(loc.tr('apply_promo')),
                      ),
                    ],
                  ),
                  if (cart.appliedCoupon != null) ...[
                    const SizedBox(height: 10),
                    Chip(
                      backgroundColor: AppColors.successSoft,
                      label: Text(
                        '${cart.appliedCoupon!.code} (-${CurrencyUtils.formatSar(summary.discount, isArabic: isArabic)})',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      deleteIcon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      onDeleted: () {
                        ref.read(cartProvider.notifier).removeCoupon();
                        _promoCtrl.clear();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Financial Breakdown (Exact halala math + ZATCA VAT)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row(
                    loc.tr('subtotal'),
                    CurrencyUtils.formatSar(summary.subtotal, isArabic: isArabic),
                  ),
                  if (summary.discountHalalas > 0)
                    _row(
                      loc.tr('discount'),
                      '-${CurrencyUtils.formatSar(summary.discount, isArabic: isArabic)}',
                      valueColor: AppColors.error,
                    ),
                  _row(
                    loc.tr('delivery_fee'),
                    summary.isFreeDelivery
                        ? loc.tr('free')
                        : CurrencyUtils.formatSar(
                            summary.deliveryFee,
                            isArabic: isArabic,
                          ),
                    valueColor: summary.isFreeDelivery ? AppColors.success : null,
                  ),
                  _row(
                    loc
                        .tr('vat_label')
                        .replaceFirst('{rate}', settings.vatRate.toStringAsFixed(0)),
                    CurrencyUtils.formatSar(
                      summary.vatAmount,
                      isArabic: isArabic,
                    ),
                  ),
                  if (settings.pricesIncludeVat)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          loc.tr('vat_included_note'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  const Divider(height: 20),
                  _row(
                    loc.tr('grand_total'),
                    CurrencyUtils.formatSar(summary.total, isArabic: isArabic),
                    bold: true,
                    valueColor: AppColors.primary,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.lock_outline_rounded, size: 18),
                      label: Text(loc.tr('proceed_checkout')),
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

  Widget _qtyBtn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 17,
          color: onTap == null ? AppColors.textMuted : AppColors.primary,
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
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
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
