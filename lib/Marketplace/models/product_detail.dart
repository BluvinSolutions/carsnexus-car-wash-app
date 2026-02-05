class ProductDetail {
  final int id;
  final String title;
  final String description;
  final double finalPrice;
  final int stock;
  final List<String> gallery;
  final bool inWishlist;
  final int inCartQty;
  final String? shippingInfo;
  final String? refundPolicy;

  ProductDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.finalPrice,
    required this.stock,
    required this.gallery,
    required this.inWishlist,
    required this.inCartQty,
    this.shippingInfo,
    this.refundPolicy,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    // price can come as number or string
    final priceRaw = json['final_price'] ?? json['price'] ?? 0;
    final double finalPrice = double.tryParse(priceRaw.toString()) ?? 0.0;

    // gallery parsing: "gallery" may be a list of urls or objects
    List<String> gallery = [];
    if (json['gallery'] is List) {
      final list = json['gallery'] as List;
      for (final item in list) {
        if (item == null) continue;
        if (item is String) gallery.add(item);
        if (item is Map && item['image'] != null) gallery.add(item['image']);
        if (item is Map && item['url'] != null) gallery.add(item['url']);
      }
    } else if (json['photos'] is List) {
      final list = json['photos'] as List;
      for (final item in list) {
        if (item == null) continue;
        if (item is String) gallery.add(item);
        if (item is Map && item['image'] != null) gallery.add(item['image']);
      }
    } else if (json['primary_image'] != null) {
      gallery.add(json['primary_image'].toString());
    }

    // sanitize gallery urls (make full path if relative)
    gallery = gallery.map((g) {
      final s = g.toString();
      if (s.startsWith('http://') || s.startsWith('https://')) return s;
      return 'https://voyzo.in/uploads/products/$s';
    }).toList();

    return ProductDetail(
      id: json['id'] as int? ?? 0,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      finalPrice: finalPrice,
      stock: (json['stock'] ?? 0) as int,
      gallery: gallery,
      inWishlist: (json['in_wishlist'] ?? json['wishlist'] ?? false) as bool,
      inCartQty: (json['cart_qty'] ?? 0) as int,
      shippingInfo: json['shipping_info'] as String?,
      refundPolicy: json['refund_policy'] as String?,
    );
  }
}
