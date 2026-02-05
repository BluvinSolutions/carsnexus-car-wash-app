class TicketReply {
  int? id;
  int? ticketId;
  String? senderName;
  String? senderEmail;
  String? message;
  String? createdAt;
  String? updatedAt;

  TicketReply({
    this.id,
    this.ticketId,
    this.senderName,
    this.senderEmail,
    this.message,
    this.createdAt,
    this.updatedAt,
  });

  factory TicketReply.fromJson(Map<String, dynamic> json) {
    return TicketReply(
      id: json['id'] as int?,
      ticketId: json['ticket_id'] as int?,
      senderName: json['sender_name'] as String?,
      senderEmail: json['sender_email'] as String?,
      message: json['message'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'sender_name': senderName,
      'sender_email': senderEmail,
      'message': message,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

