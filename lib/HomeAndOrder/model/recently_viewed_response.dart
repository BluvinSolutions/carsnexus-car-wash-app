class RecentlyViewedResponse {
  bool? success;
  List<RecentlyViewedItem>? data;

  RecentlyViewedResponse({this.success, this.data});

  RecentlyViewedResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = (json['data'] as List)
          .map((e) => RecentlyViewedItem.fromJson(e))
          .toList();
    }
  }
}

class RecentlyViewedItem {
  int? id;
  int? shopId;
  ShopData? shop;

  RecentlyViewedItem({this.id, this.shopId, this.shop});

  RecentlyViewedItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopId = json['shop_id'];
    shop = json['shop'] != null ? ShopData.fromJson(json['shop']) : null;
  }
}

class ShopData {
  int? id;
  String? name;
  String? address;
  String? image;
  dynamic avgRating;

  ShopData({this.id, this.name, this.address, this.image, this.avgRating});

  ShopData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    address = json['address'];
    image = json['image'];
    avgRating = json['avg_rating'];
  }
}
