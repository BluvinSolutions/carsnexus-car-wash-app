import 'wishlist_item.dart';

class WishlistResponse {
  final List<WishlistItem> items;

  WishlistResponse({required this.items});

  factory WishlistResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final list = (data as List)
        .map((e) => WishlistItem.fromJson(e))
        .toList();

    return WishlistResponse(items: list);
  }
}
