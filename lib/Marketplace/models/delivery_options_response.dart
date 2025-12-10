import 'cart_item.dart';
import 'blocked_cart_item.dart';

class DeliveryOptionsResponse {
  final int addressId;
  final double subtotal;
  final List<CartItem> items;
  final List<BlockedCartItem> blockedItems;

  DeliveryOptionsResponse({
    required this.addressId,
    required this.subtotal,
    required this.items,
    required this.blockedItems,
  });

  factory DeliveryOptionsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    // Safe parsing helpers
    int? toIntOrNull(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      return int.tryParse(value.toString());
    }

    double? toDoubleOrNull(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return double.tryParse(value.toString());
    }

    final addressId = toIntOrNull(data['address_id']) ?? 0;
    final subtotal = toDoubleOrNull(data['subtotal']) ?? 0.0;

    final rawItems = (data['items'] as List?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map((e) => CartItem.fromJson(e))
        .toList();

    final rawBlocked = (data['blocked_items'] as List?) ?? const [];
    final blockedItems = rawBlocked
        .whereType<Map<String, dynamic>>()
        .map((e) => BlockedCartItem.fromJson(e))
        .toList();

    return DeliveryOptionsResponse(
      addressId: addressId,
      subtotal: subtotal,
      items: items,
      blockedItems: blockedItems,
    );
  }
}
