import 'package:flutter/material.dart';
import 'package:voyzo/Theme/theme.dart';

import '../Profile/faq_screen.dart';
import 'raise_new_ticket_screen.dart';
import 'view_all_tickets_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Intro
          Text(
            'How can we help you?',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 16),

          // TASK 2: Add 4 actionable support options
          Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: AppBorderRadius.k16,
              side: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text(
                    'FAQs',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Browse frequently asked questions'),
                  onTap: () => _open(context, const FaqScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.list_outlined),
                  title: const Text(
                    'View All Ticket',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Check your support tickets'),
                  onTap: () => _open(context, const ViewAllTicketsScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.add_circle_outline),
                  title: const Text(
                    'Raise a Ticket',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Create a new support request'),
                  onTap: () => _open(context, const RaiseNewTicketScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: const Text(
                    'Chat',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text('Chat with our support team'),
                  onTap: () {
                    // TODO: Navigate to chat / messaging screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Chat feature will be available in a future update.',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Contact info (static for now)
          Text(
            'Contact us',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: AppBorderRadius.k16,
              side: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email_outlined),
                  title: Text(
                    'Email',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text('support@voyzo.com'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
