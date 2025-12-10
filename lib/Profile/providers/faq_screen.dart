import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final faqs = <Map<String, String>>[
      {
        'q': 'What is Voyzo and how does it work?',
        'a':
        'Voyzo connects you with nearby car wash and detailing service providers. '
            'You choose a service, select a vendor, pick a time slot and confirm the booking.'
      },
      {
        'q': 'What services can I book through Voyzo?',
        'a':
        'You can book car wash, interior cleaning, detailing, polishing, periodic maintenance '
            'and other vehicle care services depending on availability in your area.'
      },
      {
        'q': 'How do I pay for a service?',
        'a':
        'Payment options may include online payment and/or cash, depending on the selected vendor. '
            'You will see the available payment options while confirming the booking.'
      },
      {
        'q': 'Can I cancel or reschedule my booking?',
        'a':
        'Yes, bookings can usually be cancelled or rescheduled before the vendor starts the service. '
            'Please check the refund and cancellation policies for exact rules.'
      },
      {
        'q': 'What happens if the vendor does not show up?',
        'a':
        'If a vendor does not arrive at the scheduled time, you can raise a support request from the app. '
            'Our team will review the issue and help you with rescheduling or a refund where applicable.'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Frequently Asked Questions',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Find quick answers to common questions about bookings, payments and services.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.subText,
            ),
          ),
          const SizedBox(height: 16),
          ...faqs.map((item) {
            return Card(
              shape: const RoundedRectangleBorder(
                borderRadius: AppBorderRadius.k12,
              ),
              child: ExpansionTile(
                tilePadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                childrenPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  item['q']!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Text(
                    item['a']!,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
