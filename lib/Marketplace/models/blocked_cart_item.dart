class BlockedCartItem {
  final int cartItemId;
  final double? distanceKm;

  BlockedCartItem({
    required this.cartItemId,
    this.distanceKm,
  });

  factory BlockedCartItem.fromJson(Map<String, dynamic> json) {
    final cartItemRaw = json['cart_item_id'];
    final distanceRaw = json['distance_km'];

    final cartItemId = cartItemRaw is int
        ? cartItemRaw
        : int.tryParse(cartItemRaw.toString()) ?? 0;

    double? distanceKm;
    if (distanceRaw != null) {
      if (distanceRaw is num) {
        distanceKm = distanceRaw.toDouble();
      } else {
        distanceKm = double.tryParse(distanceRaw.toString());
      }
    }

    return BlockedCartItem(
      cartItemId: cartItemId,
      distanceKm: distanceKm,
    );
  }
}
