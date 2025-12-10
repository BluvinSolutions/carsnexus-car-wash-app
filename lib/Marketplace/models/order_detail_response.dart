class OrderDetailResponse {
  final String status;
  final int code;
  final OrderDetail order;
  final String? message;

  OrderDetailResponse({
    required this.status,
    required this.code,
    required this.order,
    this.message,
  });

  factory OrderDetailResponse.fromJson(Map<String, dynamic> json) {
    return OrderDetailResponse(
      status: json['status'] as String? ?? '',
      code: json['code'] as int? ?? 0,
      order: OrderDetail.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );
  }
}

class OrderDetail {
  final int id;
  final String orderNo;
  final String status;
  final String deliveryType;
  final double deliveryCharge;
  final double penaltyFee;
  final double amount;
  final double discount;
  final double total;
  final int paymentStatus;
  final String paymentMethod;
  final String? paymentToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? vendorName;
  final String? shopName;
  final DeliveryAddress? address;
  final List<OrderLineItem> items;

  OrderDetail({
    required this.id,
    required this.orderNo,
    required this.status,
    required this.deliveryType,
    required this.deliveryCharge,
    required this.penaltyFee,
    required this.amount,
    required this.discount,
    required this.total,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentToken,
    required this.createdAt,
    required this.updatedAt,
    this.vendorName,
    this.shopName,
    this.address,
    required this.items,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) =>
        v == null ? 0.0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0);

    final itemsJson = json['items'] as List? ?? [];

    return OrderDetail(
      id: json['id'] as int,
      orderNo: json['order_no']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      deliveryType: json['delivery_type']?.toString() ?? '',
      deliveryCharge: toDouble(json['delivery_charge']),
      penaltyFee: toDouble(json['penalty_fee']),
      amount: toDouble(json['amount']),
      discount: toDouble(json['discount']),
      total: toDouble(json['total']),
      paymentStatus: json['payment_status'] is int
          ? json['payment_status'] as int
          : int.tryParse(json['payment_status']?.toString() ?? '0') ?? 0,
      paymentMethod: json['payment_method']?.toString() ?? '',
      paymentToken: json['payment_token']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      vendorName: (json['owner']?['name'])?.toString(),
      shopName: (json['shop']?['name'])?.toString(),
      address: json['address'] != null
          ? DeliveryAddress.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      items: itemsJson
          .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class DeliveryAddress {
  final String? line1;
  final String? line2;
  final String? city;
  final String? pincode;

  DeliveryAddress({
    this.line1,
    this.line2,
    this.city,
    this.pincode,
  });

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      line1: json['address']?.toString() ?? json['line1']?.toString(),
      line2: json['landmark']?.toString() ?? json['line2']?.toString(),
      city: json['city']?.toString(),
      pincode: json['pincode']?.toString() ?? json['zipcode']?.toString(),
    );
  }
}

class OrderLineItem {
  final int id;
  final String title;
  final double price;
  final int qty;
  final String? image;

  OrderLineItem({
    required this.id,
    required this.title,
    required this.price,
    required this.qty,
    this.image,
  });

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) =>
        v == null ? 0.0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0);

    final product = json['product'] as Map<String, dynamic>?;

    return OrderLineItem(
      id: json['id'] as int? ?? 0,
      title: product?['title']?.toString() ?? '',
      price: toDouble(product?['final_price'] ?? product?['price']),
      qty: json['qty'] as int? ?? 1,
      image: product?['primary_image']?.toString(),
    );
  }
}
