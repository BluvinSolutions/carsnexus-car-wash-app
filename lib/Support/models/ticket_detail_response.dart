class TicketDetailResponse {
  final String status;
  final int code;
  final TicketDetail data;
  final String message;

  TicketDetailResponse({
    required this.status,
    required this.code,
    required this.data,
    required this.message,
  });

  factory TicketDetailResponse.fromJson(Map<String, dynamic> json) {
    return TicketDetailResponse(
      status: json['status'] ?? '',
      code: json['code'] ?? 0,
      data: TicketDetail.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] ?? '',
    );
  }
}

class TicketDetail {
  final int id;
  final String ticketId;
  final String title;
  final String message;
  final int urgency;
  final int status;
  final String date;
  final String? departmentName; // from relation if backend sends it

  TicketDetail({
    required this.id,
    required this.ticketId,
    required this.title,
    required this.message,
    required this.urgency,
    required this.status,
    required this.date,
    this.departmentName,
  });

  factory TicketDetail.fromJson(Map<String, dynamic> json) {
    return TicketDetail(
      id: json['id'] ?? 0,
      ticketId: json['ticket_id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      urgency: json['urgency'] ?? 0,
      status: json['status'] ?? 0,
      date: json['date'] ?? '',
      departmentName: json['department'] != null
          ? (json['department']['name'] ?? json['department']['title'])
          : null,
    );
  }
}
