class SimpleResponse {
  final String status;
  final int code;
  final dynamic data;
  final dynamic errors;
  final String message;

  SimpleResponse({
    required this.status,
    required this.code,
    this.data,
    this.errors,
    required this.message,
  });

  factory SimpleResponse.fromJson(Map<String, dynamic> json) {
    return SimpleResponse(
      status: json['status'] ?? '',
      code: json['code'] ?? 0,
      data: json['data'],
      errors: json['errors'],
      message: json['message'] ?? '',
    );
  }
}
