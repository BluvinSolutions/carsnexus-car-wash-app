import 'package:flutter/material.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: const GradientAppBar(
        centerTitle: false,
        leading: SizedBox.shrink(),
        title: Padding(
          padding: EdgeInsets.only(),
          child: Text(
            'Support',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Intro
          Text(
            'How can we help you?',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: 16),

          // Support options
          Column(
            children: [
              // FAQs tile
              Material(
                color: Colors.white,
                elevation: 9,
                shadowColor: Colors.black26,
                borderRadius: AppBorderRadius.k16,
                child: InkWell(
                  borderRadius: AppBorderRadius.k16,
                  onTap: () => _open(context, const FaqScreen()),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(IconData(0xf036b, fontFamily: 'MaterialIcons'), size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FAQs',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Browse frequently asked questions',
                                style: TextStyle(
                                  color: Color(0xFF616161),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // View All Tickets tile
              Material(
                color: Colors.white,
                elevation: 9,
                shadowColor: Colors.black26,
                borderRadius: AppBorderRadius.k16,
                child: InkWell(
                  borderRadius: AppBorderRadius.k16,
                  onTap: () => _open(context, const ViewAllTicketsScreen()),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.receipt_long, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'View All Ticket',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Check your support tickets',
                                style: TextStyle(
                                  color: Color(0xFF616161),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Raise a Ticket tile
              Material(
                color: Colors.white,
                elevation: 9,
                shadowColor: Colors.black26,
                borderRadius: AppBorderRadius.k16,
                child: InkWell(
                  borderRadius: AppBorderRadius.k16,
                  onTap: () => _open(context, const RaiseNewTicketScreen()),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Raise a Ticket',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Create a new support request',
                                style: TextStyle(
                                  color: Color(0xFF616161),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Chat tile
              Material(
                color: Colors.white,
                elevation: 9,
                shadowColor: Colors.black26,
                borderRadius: AppBorderRadius.k16,
                child: InkWell(
                  borderRadius: AppBorderRadius.k16,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Chat feature will be available in a future update.',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.chat_outlined, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chat',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Chat with our support team',
                                style: TextStyle(
                                  color: Color(0xFF616161),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
          const Material(
            color: Colors.white,
            elevation: 9,
            shadowColor: Colors.black26,
            borderRadius: AppBorderRadius.k16,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.email_outlined, size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'support@voyzo.com',
                          style: TextStyle(
                            color: Color(0xFF616161),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
