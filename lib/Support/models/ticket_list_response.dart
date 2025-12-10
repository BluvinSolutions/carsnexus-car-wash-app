class TicketListResponse {
  final String status;
  final int code;
  final TicketPagination data;
  final String message;

  TicketListResponse({
    required this.status,
    required this.code,
    required this.data,
    required this.message,
  });

  factory TicketListResponse.fromJson(Map<String, dynamic> json) {
    return TicketListResponse(
      status: json['status'] ?? '',
      code: json['code'] ?? 0,
      data: TicketPagination.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] ?? '',
    );
  }
}

class TicketPagination {
  final int currentPage;
  final List<Ticket> data;
  final int total;

  TicketPagination({
    required this.currentPage,
    required this.data,
    required this.total,
  });

  factory TicketPagination.fromJson(Map<String, dynamic> json) {
    return TicketPagination(
      currentPage: json['current_page'] ?? 1,
      total: json['total'] ?? 0,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Ticket {
  final int id;
  final String ticketId;
  final String title;
  final String? message;
  final int urgency; // 1,2,3
  final int status;  // 0..3
  final String date; // raw string from API

  Ticket({
    required this.id,
    required this.ticketId,
    required this.title,
    this.message,
    required this.urgency,
    required this.status,
    required this.date,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] ?? 0,
      ticketId: json['ticket_id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'],
      urgency: json['urgency'] ?? 0,
      status: json['status'] ?? 0,
      date: json['date'] ?? '',
    );
  }
}
