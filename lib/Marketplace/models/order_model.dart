class OrderModel {
  final int id;
  final String orderNo;
  final int userId;
  final int ownerId;
  final String deliveryType;
  final double deliveryCharge;
  final double penaltyFee;
  final double adminPer;
  final double amount;
  final double discount;
  final double total;
  final int paymentStatus;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final String? ownerName;

  OrderModel({
    required this.id,
    required this.orderNo,
    required this.userId,
    required this.ownerId,
    required this.deliveryType,
    required this.deliveryCharge,
    required this.penaltyFee,
    required this.adminPer,
    required this.amount,
    required this.discount,
    required this.total,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.ownerName,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json["id"] as int? ?? 0,
      orderNo: json["order_no"] as String? ?? '',
      userId: json["user_id"] as int? ?? 0,
      ownerId: json["owner_id"] as int? ?? 0,
      deliveryType: json["delivery_type"] as String? ?? '',
      deliveryCharge: _toDoubleOrNull(json["delivery_charge"]) ?? 0.0,
      penaltyFee: _toDoubleOrNull(json["penalty_fee"]) ?? 0.0,
      adminPer: _toDoubleOrNull(json["admin_per"]) ?? 0.0,
      amount: _toDoubleOrNull(json["amount"]) ?? 0.0,
      discount: _toDoubleOrNull(json["discount"]) ?? 0.0,
      total: _toDoubleOrNull(json["total"]) ?? 0.0,
      paymentStatus: json["payment_status"] as int? ?? 0,
      paymentMethod: json["payment_method"] as String? ?? '',
      status: json["status"] as String? ?? '',
      createdAt: _parseDateTime(json["created_at"]),
      ownerName: json["owner"] is Map
          ? json["owner"]["name"] as String?
          : null,
    );
  }
}

// Helper functions for safe JSON parsing
double? _toDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) {
    return DateTime.now();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return DateTime.now();
    }
  }
  return DateTime.now();
}
