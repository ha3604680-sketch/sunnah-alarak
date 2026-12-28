import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_localizations.dart';
import '../core/providers/app_providers.dart';
import '../core/utils/currency_utils.dart';
import '../core/widgets/app_network_image.dart';
import '../models/product_model.dart';

class AdminProductsTab extends ConsumerWidget {
  const AdminProductsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final productsAsync = ref.watch(adminProductsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(context, ref, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(isArabic ? 'إضافة منتج' : 'Add Product'),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (products) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, idx) {
            final p = products[idx];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    AppNetworkImage(
                      imageUrl: p.primaryImage,
                      width: 62,
                      height: 62,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.localizedName(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${CurrencyUtils.formatSar(p.price, isArabic: isArabic)} • ${isArabic ? 'المخزون' : 'Stock'}: ${p.stock}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: p.stock <= 5
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: p.isActive,
                      activeColor: AppColors.success,
                      onChanged: (val) async {
                        await ref
                            .read(firestoreServiceProvider)
                            .saveProduct(p.copyWith(isActive: val));
                        ref.invalidate(adminProductsProvider);
                        ref.invalidate(productsProvider);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openEditor(context, ref, p),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    ProductModel? existing,
  ) async {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;

    final nameArCtrl = TextEditingController(text: existing?.nameAr ?? '');
    final nameEnCtrl = TextEditingController(text: existing?.nameEn ?? '');
    final descArCtrl = TextEditingController(text: existing?.descAr ?? '');
    final descEnCtrl = TextEditingController(text: existing?.descEn ?? '');
    final priceCtrl =
        TextEditingController(text: existing?.price.toStringAsFixed(2) ?? '');
    final compareCtrl = TextEditingController(
      text: existing?.compareAtPrice?.toStringAsFixed(2) ?? '',
    );
    final stockCtrl =
        TextEditingController(text: existing?.stock.toString() ?? '20');
    final imageCtrl =
        TextEditingController(text: existing?.images.join(',') ?? '');
    String category = existing?.category ?? 'single';
    String miswakType = existing?.miswakType ?? 'medium';
    bool isFresh = existing?.isFreshToday ?? true;
    bool isUploading = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null
                      ? (isArabic ? 'إضافة منتج جديد' : 'New Product')
                      : (isArabic ? 'تعديل المنتج' : 'Edit Product'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameArCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم بالعربية (name_ar)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameEnCtrl,
                  decoration: const InputDecoration(labelText: 'Name in English (name_en)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descArCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'الوصف بالعربية (desc_ar)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description (desc_en)'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: isArabic ? 'السعر (ر.س)' : 'Price (SAR)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: compareCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: isArabic ? 'قبل الخصم' : 'Compare Price',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'المخزون' : 'Stock',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'التصنيف' : 'Category',
                  ),
                  items: AppConstants.allCategories
                      .where((c) => c != 'all')
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(loc.categoryLabel(c)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: miswakType,
                  decoration: InputDecoration(
                    labelText: loc.tr('spec_type'),
                  ),
                  items: ['hot', 'medium', 'cold']
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(loc.miswakTypeLabel(t)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => miswakType = v);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: isUploading
                      ? null
                      : () async {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 85,
                          );
                          if (picked == null) return;
                          setModalState(() => isUploading = true);
                          try {
                            final bytes = await picked.readAsBytes();
                            final fileName =
                                'products/${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
                            final refStorage = FirebaseStorage.instance
                                .ref()
                                .child(fileName);
                            await refStorage.putData(
                              bytes,
                              SettableMetadata(contentType: 'image/jpeg'),
                            );
                            final downloadUrl =
                                await refStorage.getDownloadURL();
                            final current = imageCtrl.text.trim();
                            imageCtrl.text = current.isEmpty
                                ? downloadUrl
                                : '$current, $downloadUrl';
                          } catch (e) {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isArabic
                                        ? 'فشل رفع الصورة: $e'
                                        : 'Upload failed: $e',
                                  ),
                                ),
                              );
                            }
                          } finally {
                            setModalState(() => isUploading = false);
                          }
                        },
                  icon: isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    isUploading
                        ? (isArabic ? 'جاري رفع الصورة...' : 'Uploading...')
                        : (isArabic
                            ? 'رفع صورة من الجهاز / الجوال'
                            : 'Upload Image from Device'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: imageCtrl,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'روابط الصور (تُعبأ تلقائياً بعد الرفع)'
                        : 'Image URLs (auto-filled after upload)',
                  ),
                ),
                SwitchListTile(
                  title: Text(loc.tr('fresh_today')),
                  value: isFresh,
                  onChanged: (v) => setModalState(() => isFresh = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (existing != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () async {
                          await ref
                              .read(firestoreServiceProvider)
                              .deleteProduct(existing.id);
                          ref.invalidate(adminProductsProvider);
                          ref.invalidate(productsProvider);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: isUploading
                          ? null
                          : () async {
                              final price = double.tryParse(priceCtrl.text) ?? 0;
                              final compare = double.tryParse(compareCtrl.text);
                              final stock = int.tryParse(stockCtrl.text) ?? 0;
                              final images = imageCtrl.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList();

                              final model = ProductModel(
                                id: existing?.id ?? '',
                                nameAr: nameArCtrl.text.trim(),
                                nameEn: nameEnCtrl.text.trim(),
                                descAr: descArCtrl.text.trim(),
                                descEn: descEnCtrl.text.trim(),
                                price: price,
                                compareAtPrice: compare,
                                stock: stock,
                                category: category,
                                miswakType: miswakType,
                                images: images,
                                isFreshToday: isFresh,
                                isActive: existing?.isActive ?? true,
                                soldCount: existing?.soldCount ?? 0,
                                createdAt: existing?.createdAt ?? DateTime.now(),
                              );
                              await ref
                                  .read(firestoreServiceProvider)
                                  .saveProduct(model);
                              ref.invalidate(adminProductsProvider);
                              ref.invalidate(productsProvider);
                              if (ctx.mounted) Navigator.of(ctx).pop();
                            },
                      child: Text(loc.tr('save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
