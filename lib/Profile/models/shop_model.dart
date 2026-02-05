class ShopModel {
  final int id;
  final String? name;
  final String? address;
  final String? image;

  ShopModel({required this.id, this.name, this.address, this.image});

  factory ShopModel.fromJson(Map<String, dynamic> json) => ShopModel(
        id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
        name: json['name'],
        address: json['address'],
        image: json['image'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'image': image,
      };

  // Convenience factory to create from ShopDetailsData (shape used in API)
  factory ShopModel.fromShopDetailsData(dynamic data) {
    if (data == null) return ShopModel(id: 0);
    return ShopModel(
      id: data.id ?? 0,
      name: data.name,
      address: data.address,
      image: data.image ?? data.imageUri,
    );
  }
}
