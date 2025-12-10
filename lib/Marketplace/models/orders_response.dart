import 'order_model.dart';

class OrdersResponse {
  final String status;
  final int code;
  final List<OrderModel> orders;
  final int currentPage;
  final int lastPage;

  OrdersResponse({
    required this.status,
    required this.code,
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  factory OrdersResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final list = (data['data'] as List? ?? [])
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrdersResponse(
      status: json['status'] as String? ?? '',
      code: json['code'] as int? ?? 0,
      orders: list,
      currentPage: data['current_page'] as int? ?? 1,
      lastPage: data['last_page'] as int? ?? 1,
    );
  }
}
