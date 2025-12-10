import 'cart_item.dart';

class CartResponse {
  final List<CartItem> items;
  final double subtotal;

  CartResponse({
    required this.items,
    required this.subtotal,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final itemsList = (data['items'] as List)
        .map((e) => CartItem.fromJson(e))
        .toList();

    final subtotal =
        double.tryParse(data['subtotal'].toString()) ?? 0.0;

    return CartResponse(
      items: itemsList,
      subtotal: subtotal,
    );
  }
}
