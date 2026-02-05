class BookmarkListResponse {
  final bool? success;
  final String? status;
  final int? code;
  final List<BookmarkData>? data;

  BookmarkListResponse({
    this.success,
    this.status,
    this.code,
    this.data,
  });

  factory BookmarkListResponse.fromJson(Map<String, dynamic> json) {
    return BookmarkListResponse(
      success: json['success'] as bool?,
      status: json['status'] as String?,
      code: json['code'] as int?,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => BookmarkData.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'code': code,
        'data': data?.map((item) => item.toJson()).toList(),
      };
}

class BookmarkData {
  final int id;
  final int? shop_id;
  final Map<String, dynamic>? shop;
  final String? name;
  final String? address;
  final String? image;

  BookmarkData({
    required this.id,
    this.shop_id,
    this.shop,
    this.name,
    this.address,
    this.image,
  });

  factory BookmarkData.fromJson(Map<String, dynamic> json) {
    return BookmarkData(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      shop_id: json['shop_id'] is int ? json['shop_id'] : int.tryParse('${json['shop_id']}') ?? 0,
      shop: json['shop'] as Map<String, dynamic>?,
      name: json['name'] as String?,
      address: json['address'] as String?,
      image: json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shop_id,
        'shop': shop,
        'name': name,
        'address': address,
        'image': image,
      };
}

class BookmarkToggleResponse {
  final bool? success;
  final String? status;
  final int? code;
  final bool? bookmarked;
  final Map<String, dynamic>? data;

  BookmarkToggleResponse({
    this.success,
    this.status,
    this.code,
    this.bookmarked,
    this.data,
  });

  factory BookmarkToggleResponse.fromJson(Map<String, dynamic> json) {
    return BookmarkToggleResponse(
      success: json['success'] as bool?,
      status: json['status'] as String?,
      code: json['code'] as int?,
      bookmarked: json['bookmarked'] as bool?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'code': code,
        'bookmarked': bookmarked,
        'data': data,
      };
}

class BookmarkCheckResponse {
  final bool? success;
  final String? status;
  final int? code;
  final bool? bookmarked;

  BookmarkCheckResponse({
    this.success,
    this.status,
    this.code,
    this.bookmarked,
  });

  factory BookmarkCheckResponse.fromJson(Map<String, dynamic> json) {
    return BookmarkCheckResponse(
      success: json['success'] as bool?,
      status: json['status'] as String?,
      code: json['code'] as int?,
      bookmarked: json['bookmarked'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'code': code,
        'bookmarked': bookmarked,
      };
}
