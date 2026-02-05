import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:voyzo/Support/models/ticket_detail_response.dart';
import 'package:flutter/foundation.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Support/models/ticket_list_response.dart';
import 'package:voyzo/Support/models/ticket_reply.dart';

class SupportTicketsProvider extends ChangeNotifier {
  final RestClient api;

  SupportTicketsProvider(this.api);

  // Map UI tab labels -> backend status int
  static const Map<String, int> _statusToInt = {
    'Open': 0,
    'In Progress': 1,
    'Completed': 2,
    'Closed': 3,
  };

  final Map<String, List<Ticket>> _tickets = {
    'Open': [],
    'In Progress': [],
    'Completed': [],
    'Closed': [],
  };

  final Map<String, bool> _isLoading = {
    'Open': false,
    'In Progress': false,
    'Completed': false,
    'Closed': false,
  };

  final Map<String, String?> _error = {
    'Open': null,
    'In Progress': null,
    'Completed': null,
    'Closed': null,
  };

  // Reply management
  List<TicketReply> replies = [];
  bool repliesLoading = false;
  bool replyLoading = false;

  List<Ticket> ticketsByStatus(String status) =>
      _tickets[status] ?? const [];

  bool isLoading(String status) => _isLoading[status] ?? false;

  String? error(String status) => _error[status];

  /// Load tickets for the given status/tab
  Future<void> fetchTickets(
      String statusLabel, {
        int page = 1,
        bool refresh = false,
      }) async {
    final statusInt = _statusToInt[statusLabel] ?? 0;

    _isLoading[statusLabel] = true;
    _error[statusLabel] = null;
    if (refresh) _tickets[statusLabel] = [];
    notifyListeners();

    try {
      final res = await api.getTicketsByStatus(statusInt, page);
      final List<Ticket> newTickets = res.data.data;

      if (page == 1 || refresh) {
        _tickets[statusLabel] = newTickets;
      } else {
        _tickets[statusLabel] = [
          ..._tickets[statusLabel]!,
          ...newTickets,
        ];
      }
    } catch (e, st) {
      log('Error fetching tickets for $statusLabel',
          error: e, stackTrace: st);
      _error[statusLabel] = 'Failed to load tickets';
    } finally {
      _isLoading[statusLabel] = false;
      notifyListeners();
    }
  }

  /// Create a new ticket
  Future<bool> createTicket({
    required String name,
    required String email,
    required String phoneNo,
    required int departmentId,
    required int relatedServiceId,
    required int priority, // 1=Low,2=Medium,3=High
    required String subject,
    required String message,
    String? bookingId,
    List<MultipartFile>? attachments,
  }) async {
    try {
      await api.createTicket(
        name,
        email,
        phoneNo,
        departmentId,
        relatedServiceId,
        priority,
        subject,
        message,
        bookingId,
        attachments,
      );

      // After creating, refresh Open tickets
      await fetchTickets('Open', page: 1, refresh: true);
      return true;
    } catch (e, st) {
      log('Error creating ticket', error: e, stackTrace: st);
      return false;
    }
  }

  /// Fetch a single ticket's details by numeric id.
  /// Returns `TicketDetail` on success, or `null` on error.
  Future<TicketDetail?> fetchTicketDetail(int id) async {
    try {
      final res = await api.getTicketDetails(id);
      return res.data;
    } on DioException catch (e, st) {
      log('Error fetching ticket detail for id=$id', error: e, stackTrace: st);
      final statusCode = e.response?.statusCode;
      final url = e.requestOptions.uri.toString();
      final data = e.response?.data;
      log('Ticket detail API error: statusCode=$statusCode url=$url');
      log('Ticket detail raw response: $data');
      return null;
    } catch (e, st) {
      log('Unknown error fetching ticket detail for id=$id',
          error: e, stackTrace: st);
      return null;
    }
  }

  /// Fetch all replies for a ticket by ID
  Future<void> fetchReplies(int ticketId) async {
    try {
      repliesLoading = true;
      notifyListeners();

      final response = await api.getTicketReplies(ticketId);

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = response.data;

        if (json['success'] == true && json['data'] != null) {
          final List<dynamic> repliesData = json['data'] as List<dynamic>;
          replies = repliesData
              .map((reply) => TicketReply.fromJson(reply as Map<String, dynamic>))
              .toList();
        } else {
          replies = [];
        }
      } else {
        replies = [];
      }

      repliesLoading = false;
      notifyListeners();
    } catch (e, st) {
      log('Error fetching ticket replies for id=$ticketId', error: e, stackTrace: st);
      replies = [];
      repliesLoading = false;
      notifyListeners();
    }
  }

  /// Send a reply to a ticket
  Future<bool> sendReply(int ticketId, String message) async {
    try {
      replyLoading = true;
      notifyListeners();

      final response = await api.replyToTicket(
        ticketId,
        {'message': message},
      );

      replyLoading = false;
      notifyListeners();

      if ((response.code ?? 0) == 200 || (response.code ?? 0) == 201) {
        // Refresh replies list after sending
        await fetchReplies(ticketId);
        return true;
      } else {
        log('Error sending reply: ${response.message ?? "Unknown error"}');
        return false;
      }
    } catch (e, st) {
      log('Error sending ticket reply', error: e, stackTrace: st);
      replyLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a reply by ID
  Future<bool> deleteReply(int replyId, int ticketId) async {
    try {
      final response = await api.deleteReply(replyId);

      if ((response.code ?? 0) == 200 || (response.code ?? 0) == 204) {
        // Remove from local list
        replies.removeWhere((reply) => reply.id == replyId);
        notifyListeners();
        return true;
      } else {
        log('Error deleting reply: ${response.message ?? "Unknown error"}');
        return false;
      }
    } catch (e, st) {
      log('Error deleting ticket reply', error: e, stackTrace: st);
      return false;
    }
  }
}
