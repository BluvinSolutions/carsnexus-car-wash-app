import 'shop_model.dart';

class BookmarkModel {
  final int id;              // bookmark ID from backend
  final int shopId;          // shop ID
  final String? shopName;
  final String? shopAddress;
  final String? shopImage;
  final ShopModel shop;      // nested model for UI

  BookmarkModel({
    required this.id,
    required this.shopId,
    this.shopName,
    this.shopAddress,
    this.shopImage,
    required this.shop,
  });

  factory BookmarkModel.fromJson(Map<dynamic, dynamic> json) {
    final idVal = json['id'];
    final shopIdVal = json['shop_id'];
    
    // Support both nested and flat response shapes
    final shopMap = json['shop'] ?? {};
    final shopId = shopIdVal is int
        ? shopIdVal
        : int.tryParse('$shopIdVal') ?? 0;
    
    // Extract flat fields if present (for flat response shape)
    final shopName = json['name'] ?? shopMap['name'];
    final shopAddress = json['address'] ?? shopMap['address'];
    final shopImage = json['image'] ?? shopMap['image'];
    
    // Build ShopModel from nested shop object or flat fields
    final shopModel = ShopModel(
      id: shopId,
      name: shopName,
      address: shopAddress,
      image: shopImage,
    );
    
    return BookmarkModel(
      id: idVal is int ? idVal : int.tryParse('$idVal') ?? 0,
      shopId: shopId,
      shopName: shopName,
      shopAddress: shopAddress,
      shopImage: shopImage,
      shop: shopModel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'shopName': shopName,
        'shopAddress': shopAddress,
        'shopImage': shopImage,
        'shop': shop.toJson(),
      };
}
