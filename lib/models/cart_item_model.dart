import '../core/utils/currency_utils.dart';
import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  final int quantity;

  const CartItemModel({
    required this.product,
    required this.quantity,
  });

  int get unitPriceHalalas => CurrencyUtils.toHalalas(product.price);
  int get lineTotalHalalas => unitPriceHalalas * quantity;
  double get lineTotal => CurrencyUtils.fromHalalas(lineTotalHalalas);

  CartItemModel copyWith({ProductModel? product, int? quantity}) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toOrderItemMap() => {
        'productId': product.id,
        'name_ar': product.nameAr,
        'name_en': product.nameEn,
        'unitPrice': double.parse(product.price.toStringAsFixed(2)),
        'quantity': quantity,
        'lineTotal': double.parse(lineTotal.toStringAsFixed(2)),
        'image': product.primaryImage,
      };
}
