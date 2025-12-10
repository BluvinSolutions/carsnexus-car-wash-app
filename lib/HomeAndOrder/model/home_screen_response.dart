class HomeScreenResponse {
  dynamic msg;
  Data? data;
  bool? success;

  HomeScreenResponse({this.msg, this.data, this.success});

  HomeScreenResponse.fromJson(Map<String, dynamic> json) {
    msg = json["msg"];
    if (json["data"] is Map) {
      data = json["data"] == null ? null : Data.fromJson(json["data"]);
    }
    if (json["success"] is bool) {
      success = json["success"];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map["msg"] = msg;
    if (data != null) {
      map["data"] = data?.toJson();
    }
    map["success"] = success;
    return map;
  }
}

class Data {
  List<Services>? category;
  List<PopularServices>? popular;
  List<BestShops>? best;

  Data({this.category, this.popular, this.best});

  Data.fromJson(Map<String, dynamic> json) {
    if (json["category"] is List) {
      category = json["category"] == null
          ? null
          : (json["category"] as List)
          .map((e) => Services.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (json["popular"] is List) {
      popular = json["popular"] == null
          ? null
          : (json["popular"] as List)
          .map((e) => PopularServices.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (json["best"] is List) {
      best = json["best"] == null
          ? null
          : (json["best"] as List)
          .map((e) => BestShops.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    if (category != null) {
      map["category"] = category?.map((e) => e.toJson()).toList();
    }
    if (popular != null) {
      map["popular"] = popular?.map((e) => e.toJson()).toList();
    }
    if (best != null) {
      map["best"] = best?.map((e) => e.toJson()).toList();
    }
    return map;
  }
}

/// Extended to support nearby shops, distance, and flags.
class BestShops {
  String? name;
  int? id;
  String? image;
  String? address;
  String? imageUri;
  String? avgRating;

  double? latitude;
  double? longitude;
  double? distance;

  int? isBest;
  int? isPopular;

  String? serviceId;
  String? employeeId;
  String? packageId;

  List<String>? serviceNames;
  List<String>? packageNames;
  List<String>? employeeNames;

  BestShops({
    this.name,
    this.id,
    this.image,
    this.address,
    this.imageUri,
    this.avgRating,
    this.latitude,
    this.longitude,
    this.distance,
    this.isBest,
    this.isPopular,
    this.serviceId,
    this.employeeId,
    this.packageId,
    this.serviceNames,
    this.packageNames,
    this.employeeNames,
  });

  BestShops.fromJson(Map<String, dynamic> json) {
    if (json["name"] is String) name = json["name"];
    if (json["id"] is int) id = json["id"];
    if (json["image"] is String) image = json["image"];
    if (json["address"] is String) address = json["address"];
    if (json["imageUri"] is String) imageUri = json["imageUri"];

    // PHASE 2: average rating always stored as string
    if (json.containsKey("avg_rating") && json["avg_rating"] != null) {
      avgRating = json["avg_rating"].toString();
    } else {
      avgRating = "0.0";
    }

    // PHASE 2: latitude can be string or number
    if (json["latitude"] != null) {
      latitude = double.tryParse(json["latitude"].toString());
    }

    // PHASE 2: longitude can be string or number
    if (json["longitude"] != null) {
      longitude = double.tryParse(json["longitude"].toString());
    }

    // PHASE 2: distance: always safe numeric, default 0
    if (json["distance"] != null) {
      distance = double.tryParse(json["distance"].toString()) ?? 0.0;
    } else {
      distance = 0.0;
    }

    if (json["is_best"] is int) {
      isBest = json["is_best"] as int;
    }
    if (json["is_popular"] is int) {
      isPopular = json["is_popular"] as int;
    }

    // PHASE 2: service_id, employee_id, and package_id may be lists or strings
    if (json["service_id"] != null) {
      serviceId = json["service_id"].toString();
    }
    if (json["employee_id"] != null) {
      employeeId = json["employee_id"].toString();
    }
    if (json["package_id"] != null) {
      packageId = json["package_id"].toString();
    }

    if (json["service_names"] is List) {
      serviceNames = (json["service_names"] as List)
          .whereType<String>()
          .toList();
    }
    if (json["package_names"] is List) {
      packageNames = (json["package_names"] as List)
          .whereType<String>()
          .toList();
    }
    if (json["employee_names"] is List) {
      employeeNames = (json["employee_names"] as List)
          .whereType<String>()
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map["name"] = name;
    map["id"] = id;
    map["image"] = image;
    map["address"] = address;
    map["imageUri"] = imageUri;
    map["avg_rating"] = avgRating;
    map["latitude"] = latitude;
    map["longitude"] = longitude;
    map["distance"] = distance;
    map["is_best"] = isBest;
    map["is_popular"] = isPopular;
    map["service_id"] = serviceId;
    map["employee_id"] = employeeId;
    map["package_id"] = packageId;
    map["service_names"] = serviceNames;
    map["package_names"] = packageNames;
    map["employee_names"] = employeeNames;
    return map;
  }
}

class PopularServices {
  String? name;
  int? id;
  String? image;
  String? imageUri;
  String? avgRating;

  PopularServices({
    this.name,
    this.id,
    this.image,
    this.imageUri,
    this.avgRating,
  });

  PopularServices.fromJson(Map<String, dynamic> json) {
    if (json["name"] is String) {
      name = json["name"];
    }
    if (json["id"] is int) {
      id = json["id"];
    }
    if (json["image"] is String) {
      image = json["image"];
    }
    if (json["imageUri"] is String) {
      imageUri = json["imageUri"];
    }
    if (json["avg_rating"] is String) {
      avgRating = json["avg_rating"];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map["name"] = name;
    map["id"] = id;
    map["image"] = image;
    map["imageUri"] = imageUri;
    map["avg_rating"] = avgRating;
    return map;
  }
}

class Services {
  int? id;
  String? name;
  String? icon;
  int? isTrending;
  int? status;
  String? imageUri;

  Services({
    this.id,
    this.name,
    this.icon,
    this.isTrending,
    this.status,
    this.imageUri,
  });

  Services.fromJson(Map<String, dynamic> json) {
    if (json["id"] is int) {
      id = json["id"];
    }
    if (json["name"] is String) {
      name = json["name"];
    }
    if (json["icon"] is String) {
      icon = json["icon"];
    }
    if (json["is_trending"] is int) {
      isTrending = json["is_trending"];
    }
    if (json["status"] is int) {
      status = json["status"];
    }
    if (json["imageUri"] is String) {
      imageUri = json["imageUri"];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map["id"] = id;
    map["name"] = name;
    map["icon"] = icon;
    map["is_trending"] = isTrending;
    map["status"] = status;
    map["imageUri"] = imageUri;
    return map;
  }
}
