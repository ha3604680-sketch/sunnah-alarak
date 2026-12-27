import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../models/product_model.dart';

/// Responsive branded Product Card with:
/// - Pure white background (#FFFFFF), elevation 2, thin gold border (#E5D9B6)
/// - Fresh Today / Out of Stock / Discount badges
/// - Original & discounted price formatting (`toStringAsFixed(2)`)
/// - Quick Add button automatically disabled when stock == 0
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image + Badges
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(imageUrl: product.primaryImage),
                  if (product.isOutOfStock)
                    Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          loc.tr('out_of_stock'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.isFreshToday && !product.isOutOfStock)
                          _badge(loc.tr('fresh_today'), AppColors.success),
                        if (product.hasDiscount && !product.isOutOfStock) ...[
                          const SizedBox(height: 4),
                          _badge(
                            '-${product.discountPercent}%',
                            AppColors.error,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Details & Quick Add
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.localizedName(isArabic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          CurrencyUtils.formatSar(
                            product.price,
                            isArabic: isArabic,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        if (product.hasDiscount)
                          Text(
                            CurrencyUtils.formatAmount(product.compareAtPrice!),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton.icon(
                        onPressed: product.isOutOfStock ? null : onQuickAdd,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: product.isOutOfStock
                              ? AppColors.divider
                              : AppColors.primary,
                          foregroundColor: product.isOutOfStock
                              ? AppColors.textMuted
                              : Colors.white,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: Icon(
                          product.isOutOfStock
                              ? Icons.block_rounded
                              : Icons.add_shopping_cart_rounded,
                          size: 16,
                        ),
                        label: Text(
                          product.isOutOfStock
                              ? loc.tr('out_of_stock')
                              : loc.tr('add_to_cart'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
