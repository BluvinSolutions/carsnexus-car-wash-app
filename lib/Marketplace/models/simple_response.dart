class SimpleResponse {
  final String? status;
  final int? code;
  final bool? success;
  final String? message;
  final dynamic data;
  final dynamic errors;

  SimpleResponse({
    this.status,
    this.code,
    this.success,
    this.message,
    this.data,
    this.errors,
  });

  factory SimpleResponse.fromJson(Map<String, dynamic> json) {
    return SimpleResponse(
      status: json['status'] as String?,
      code: json['code'] as int?,
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'],
      errors: json['errors'],
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'code': code,
        'success': success,
        'message': message,
        'data': data,
        'errors': errors,
      };
}
