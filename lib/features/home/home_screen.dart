import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/error_state_widget.dart';
import '../../models/banner_model.dart';
import '../../models/product_model.dart';
import '../../services/firebase_service.dart';
import '../cart/cart_controller.dart';
import '../notifications/notifications_screen.dart';
import '../product_details/product_details_screen.dart';
import 'widgets/banner_carousel.dart';
import 'widgets/product_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final selectedCat = ref.watch(selectedCategoryProvider);
    final cartCount = ref.watch(cartProvider).totalItemCount;
    final bannersAsync = ref.watch(bannersProvider);
    final productsAsync = ref.watch(productsProvider);
    final isOnlineAsync = ref.watch(isOnlineProvider);

    final isOffline = isOnlineAsync.valueOrNull == false;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent, width: 1.4),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                loc.tr('app_name'),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Instant AR / EN Toggle Button
          TextButton.icon(
            onPressed: () => ref.read(localeProvider.notifier).toggleLocale(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: const Icon(Icons.language_rounded, size: 18),
            label: Text(
              loc.tr('switch_lang'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          // Notifications Button
          IconButton(
            tooltip: loc.tr('notifications'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          // Live Cart Badge Button
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: loc.tr('nav_cart'),
                onPressed: () => ref.read(navIndexProvider.notifier).state = 1,
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (cartCount > 0)
                PositionedDirectional(
                  top: 7,
                  end: 6,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      constraints: const BoxConstraints(minWidth: 18),
                      child: Text(
                        '$cartCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isOffline
          ? ErrorStateWidget(
              isOffline: true,
              onRetry: () {
                ref.invalidate(productsProvider);
                ref.invalidate(bannersProvider);
              },
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                ref.invalidate(productsProvider);
                ref.invalidate(bannersProvider);
              },
              child: CustomScrollView(
                slivers: [
                  if (!FirebaseService.isInitialized)
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.goldBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loc.tr('demo_banner'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Auto-scroll Banner Carousel
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 14),
                      child: bannersAsync.when(
                        data: (banners) => BannerCarousel(
                          banners: banners,
                          onBannerTap: (banner) =>
                              _handleBannerTap(context, ref, banner),
                        ),
                        loading: () => const SizedBox(
                          height: 172,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                  ),

                  // Category Filter Chips
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 46,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.allCategories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final cat = AppConstants.allCategories[idx];
                          final isSelected = selectedCat == cat;
                          return ChoiceChip(
                            label: Text(loc.categoryLabel(cat)),
                            selected: isSelected,
                            onSelected: (_) {
                              ref.read(selectedCategoryProvider.notifier).state =
                                  cat;
                            },
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                  // Responsive Products Grid
                  productsAsync.when(
                    loading: () => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (err, _) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorStateWidget(
                        message: err.toString(),
                        onRetry: () => ref.invalidate(productsProvider),
                      ),
                    ),
                    data: (allProducts) {
                      final filtered = selectedCat == 'all'
                          ? allProducts
                          : allProducts
                              .where((p) => p.category == selectedCat)
                              .toList();

                      if (filtered.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              loc.tr('no_products'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        );
                      }

                      final cols = Responsive.productColumns(context);
                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = filtered[index];
                              return ProductCard(
                                product: product,
                                onTap: () => _openProduct(
                                  context,
                                  product,
                                  allProducts,
                                ),
                                onQuickAdd: () =>
                                    _quickAdd(context, ref, product, isArabic),
                              );
                            },
                            childCount: filtered.length,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: cols >= 3 ? 0.72 : 0.65,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  void _openProduct(
    BuildContext context,
    ProductModel product,
    List<ProductModel> allProducts,
  ) {
    final similar = allProducts
        .where((p) => p.id != product.id && p.category == product.category)
        .take(4)
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          product: product,
          similarProducts: similar,
        ),
      ),
    );
  }

  void _quickAdd(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
    bool isArabic,
  ) {
    final ok = ref.read(cartProvider.notifier).addProduct(product, qty: 1);
    final loc = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? loc.tr('added_to_cart') : loc.tr('max_stock_reached'),
        ),
        backgroundColor: ok ? AppColors.primary : AppColors.warning,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  Future<void> _handleBannerTap(
    BuildContext context,
    WidgetRef ref,
    BannerModel banner,
  ) async {
    final loc = AppLocalizations.of(context);
    if (banner.targetType == 'product' && banner.targetValue.isNotEmpty) {
      final list = ref.read(productsProvider).valueOrNull ?? [];
      final match = list.where((p) => p.id == banner.targetValue);
      if (match.isNotEmpty) {
        _openProduct(context, match.first, list);
      }
    } else if (banner.targetType == 'coupon' && banner.targetValue.isNotEmpty) {
      final err =
          await ref.read(cartProvider.notifier).applyCoupon(banner.targetValue);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            err == null
                ? '${loc.tr('promo_applied')}: ${banner.targetValue}'
                : loc.tr(err),
          ),
        ),
      );
    }
  }
}
