import 'product.dart';

class CartItem {
  final int id;
  final int qty;
  final Product product;

  CartItem({
    required this.id,
    required this.qty,
    required this.product,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Safe parsing helpers
    int? toIntOrNull(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      return int.tryParse(value.toString());
    }

    return CartItem(
      id: toIntOrNull(json["id"]) ?? 0,
      qty: toIntOrNull(json["qty"]) ?? 0,
      product: Product.fromJson(json["product"]),
    );
  }
}
