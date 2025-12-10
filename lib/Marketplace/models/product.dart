class Product {
  final int id;
  final String title;
  final double finalPrice;
  final int stock;
  final String estimatedDate;
  final String? image;

  Product({
    required this.id,
    required this.title,
    required this.finalPrice,
    required this.stock,
    required this.estimatedDate,
    this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final dynamic finalPriceRaw = json['final_price'] ?? 0;

    // raw image field from backend (can be relative path)
    String? rawImage;
    if (json['image'] != null) {
      rawImage = json['image'] as String?;
    } else if (json['image_url'] != null) {
      rawImage = json['image_url'] as String?;
    } else if (json['thumbnail'] != null) {
      rawImage = json['thumbnail'] as String?;
    } else if (json['primary_image'] != null) {
      rawImage = json['primary_image'] as String?;
    } else if (json['featured_image'] != null) {
      rawImage = json['featured_image'] as String?;
    } else if (json['photo'] != null) {
      rawImage = json['photo'] as String?;
    } else if (json['photos'] is List && (json['photos'] as List).isNotEmpty) {
      // If photos is an array, try to get the first one
      final photos = json['photos'] as List;
      if (photos.isNotEmpty && photos[0] is Map) {
        final firstPhoto = photos[0] as Map<String, dynamic>;
        rawImage = firstPhoto['image'] ?? firstPhoto['url'] ?? firstPhoto['path'];
      }
    }

    // Build full URL if it's a relative path
    String? image;
    if (rawImage != null && rawImage.isNotEmpty) {
      // If backend already sends full http/https URL, use as is
      if (rawImage.startsWith('http://') || rawImage.startsWith('https://')) {
        image = rawImage;
      } else {
        // PRODUCT IMAGES ALWAYS COME FROM:
        // https://voyzo.in/uploads/products/{filename}
        const String productBase = 'https://voyzo.in/uploads/products/';
        image = '$productBase$rawImage';
      }
    }


    return Product(
      id: json['id'] as int? ?? 0,
      title: (json['title'] ?? '') as String,
      finalPrice: double.tryParse(finalPriceRaw.toString()) ?? 0.0,
      stock: (json['stock'] ?? 0) as int,
      estimatedDate: (json['estimated_date'] ?? '') as String,
      image: image,
    );
  }
}
