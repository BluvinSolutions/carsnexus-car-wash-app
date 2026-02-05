import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Widgets/gradient_button.dart';
import 'package:voyzo/Support/models/ticket_detail_response.dart';
import 'package:voyzo/Support/providers/support_tickets_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;
  final String ticketCode;
  final String subject;
  final int status;  // 0=open,1=in-progress,2=completed,3=closed
  final int urgency; // 1=low,2=medium,3=high

  const TicketDetailScreen({
    super.key,
    required this.ticketId,
    required this.ticketCode,
    required this.subject,
    required this.status,
    required this.urgency,
  });

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late TextEditingController _replyController;

  @override
  void initState() {
    super.initState();
    _replyController = TextEditingController();

    // Load replies after the first frame
    Future.delayed(Duration.zero, () {
      Provider.of<SupportTicketsProvider>(context, listen: false)
          .fetchReplies(widget.ticketId);
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  String get _statusLabel {
    switch (widget.status) {
      case 1:
        return 'In Progress';
      case 2:
        return 'Completed';
      case 3:
        return 'Closed';
      case 0:
      default:
        return 'Open';
    }
  }

  Color get _statusColor {
    switch (widget.status) {
      case 1:
        return Colors.orange.shade100;
      case 2:
        return Colors.green.shade100;
      case 3:
        return Colors.grey.shade300;
      case 0:
      default:
        return Colors.teal.shade100;
    }
  }

  String get _priorityLabel {
    switch (widget.urgency) {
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
    switch (widget.urgency) {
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
    return Scaffold(
      appBar: GradientAppBar(
        centerTitle: false,
        leading: const BackButton(color: Colors.white),
        title: Text(
          'Ticket ${widget.ticketCode}',
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      body: FutureBuilder<TicketDetail?>(
        future: Provider.of<SupportTicketsProvider>(context, listen: false)
            .fetchTicketDetail(widget.ticketId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text(
                'Failed to load ticket details',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final detail = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card (similar to top bar on web)
                Text(
                  'Ticket #${widget.ticketCode} - ${widget.subject}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),

                // Ticket Information card
                Card(
                  color: Colors.white,
                  shadowColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline),
                            SizedBox(width: 8),
                            Text(
                              'Ticket Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _infoRow('Department:', detail.departmentName ?? '-'),
                        const SizedBox(height: 8),
                        _infoRow('Submitted:', detail.date),
                        const SizedBox(height: 8),
                        _infoRow('Status / Priority:', ''),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _statusLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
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

                const SizedBox(height: 16),

                // Subject / message card
                Card(
                  color: Colors.white,
                  shadowColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subject: ${widget.subject}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          detail.message,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Replies section - Dynamic
                const Text(
                  'Replies',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Consumer<SupportTicketsProvider>(
                  builder: (context, provider, child) {
                    if (provider.repliesLoading) {
                      return const Card(
                        color: Colors.white,
                        shadowColor: Colors.grey,
                        elevation: 0,
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      );
                    }

                    if (provider.replies.isEmpty) {
                      return const Card(
                        color: Colors.white,
                        shadowColor: Colors.grey,
                        elevation: 0,
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'No replies yet.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: provider.replies.map((reply) {
                        return Card(
                          color: Colors.white,
                          shadowColor: Colors.grey,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          reply.senderName ?? 'Unknown',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          reply.senderEmail ?? '',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      reply.createdAt ?? '',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  reply.message ?? '',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Reply form - Dynamic
                Consumer<SupportTicketsProvider>(
                  builder: (context, provider, child) {
                    return Card(
                      color: Colors.white,
                      shadowColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Message',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _replyController,
                              maxLines: 4,
                              enabled: !provider.replyLoading,
                              decoration: InputDecoration(
                                hintText: 'Type your reply...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                onPressed: provider.replyLoading
                                    ? null
                                    : () async {
                                        if (_replyController.text.trim().isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: 'Please enter a message',
                                          );
                                          return;
                                        }

                                        final success = await provider.sendReply(
                                          widget.ticketId,
                                          _replyController.text.trim(),
                                        );

                                        if (success) {
                                          _replyController.clear();
                                          Fluttertoast.showToast(
                                            msg: 'Reply sent successfully',
                                          );
                                        } else {
                                          Fluttertoast.showToast(
                                            msg: 'Failed to send reply',
                                          );
                                        }
                                      },
                                icon: provider.replyLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.send),
                                label: provider.replyLoading
                                    ? const Text('Sending...')
                                    : const Text('Send Reply'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget _infoRow(String label, String value) {
  return RichText(
    text: TextSpan(
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black,
      ),
      children: [
        TextSpan(
          text: '$label ',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        TextSpan(text: value),
      ],
    ),
  );
}
