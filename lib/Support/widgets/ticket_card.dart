import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';
import '../models/ticket_list_response.dart';

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback? onViewPressed; // still here so other code compiles, but not used

  const TicketCard({
    super.key,
    required this.ticket,
    this.onViewPressed,
  });

  String get _priorityLabel {
    switch (ticket.urgency) {
      case 3:
        return 'High';
      case 2:
        return 'Medium';
      case 1:
      default:
        return 'Low';
    }
  }

  Color get _priorityColor {
    switch (ticket.urgency) {
      case 3:
        return Colors.redAccent.withOpacity(0.15);
      case 2:
        return Colors.orangeAccent.withOpacity(0.15);
      case 1:
      default:
        return Colors.green.withOpacity(0.15);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onViewPressed,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: ticket id ONLY (no eye icon)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.ticketId,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Last Updated: ${ticket.date}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ticket.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _priorityColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _priorityLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
