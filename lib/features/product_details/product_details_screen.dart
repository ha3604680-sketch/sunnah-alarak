import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/widgets/app_network_image.dart';
import '../../models/product_model.dart';
import '../cart/cart_controller.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  final List<ProductModel> similarProducts;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.similarProducts = const [],
  });

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _selectedImageIdx = 0;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final p = widget.product;
    final images = p.images.isNotEmpty ? p.images : [''];

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('product_details'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Zoomable Image Gallery
            Container(
              height: 300,
              color: AppColors.surface,
              child: PageView.builder(
                itemCount: images.length,
                onPageChanged: (idx) => setState(() => _selectedImageIdx = idx),
                itemBuilder: (context, idx) {
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 3.5,
                    child: AppNetworkImage(
                      imageUrl: images[idx],
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
            if (images.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (idx) => Container(
                      width: idx == _selectedImageIdx ? 20 : 8,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: idx == _selectedImageIdx
                            ? AppColors.primary
                            : AppColors.goldBorder,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (p.isFreshToday && !p.isOutOfStock)
                        _pill(loc.tr('fresh_today'), AppColors.success),
                      if (p.isOutOfStock)
                        _pill(loc.tr('out_of_stock'), AppColors.error)
                      else
                        _pill(
                          '${loc.tr('stock_available')}: ${p.stock}',
                          AppColors.primary,
                        ),
                      if (p.hasDiscount)
                        _pill('-${p.discountPercent}%', AppColors.error),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(
                    p.localizedName(isArabic),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        CurrencyUtils.formatSar(p.price, isArabic: isArabic),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      if (p.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Text(
                          CurrencyUtils.formatSar(
                            p.compareAtPrice!,
                            isArabic: isArabic,
                          ),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    p.localizedDesc(isArabic),
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.55,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Miswak Specifications Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.tr('miswak_specs'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const Divider(height: 20),
                          _specRow(
                            Icons.local_fire_department_outlined,
                            loc.tr('spec_type'),
                            loc.miswakTypeLabel(p.miswakType),
                          ),
                          _specRow(
                            Icons.straighten_rounded,
                            loc.tr('spec_thickness'),
                            p.thickness,
                          ),
                          _specRow(
                            Icons.height_rounded,
                            loc.tr('spec_length'),
                            p.length,
                          ),
                          _specRow(
                            Icons.ac_unit_rounded,
                            loc.tr('spec_storage'),
                            p.localizedStorage(isArabic),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Quantity Selector (capped strictly to available stock)
                  if (!p.isOutOfStock)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.tr('quantity'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.goldBorder),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: _qty > 1
                                    ? () => setState(() => _qty--)
                                    : null,
                                icon: const Icon(Icons.remove_rounded),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  '$_qty',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _qty < p.stock
                                    ? () => setState(() => _qty++)
                                    : null,
                                icon: const Icon(Icons.add_rounded),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                  // Similar Products
                  if (widget.similarProducts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      loc.tr('similar_products'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 170,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.similarProducts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, idx) {
                          final sp = widget.similarProducts[idx];
                          return SizedBox(
                            width: 140,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailsScreen(
                                        product: sp,
                                        similarProducts: widget.similarProducts,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: AppNetworkImage(
                                        imageUrl: sp.primaryImage,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sp.localizedName(isArabic),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            CurrencyUtils.formatSar(
                                              sp.price,
                                              isArabic: isArabic,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.goldBorder)),
          ),
          child: ElevatedButton.icon(
            onPressed: p.isOutOfStock
                ? null
                : () {
                    final ok = ref
                        .read(cartProvider.notifier)
                        .addProduct(p, qty: _qty);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? loc.tr('added_to_cart')
                              : loc.tr('max_stock_reached'),
                        ),
                      ),
                    );
                  },
            icon: Icon(
              p.isOutOfStock
                  ? Icons.block_rounded
                  : Icons.add_shopping_cart_rounded,
            ),
            label: Text(
              p.isOutOfStock
                  ? loc.tr('out_of_stock')
                  : '${loc.tr('add_to_cart')} • ${CurrencyUtils.formatSar(p.price * _qty, isArabic: isArabic)}',
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _specRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
