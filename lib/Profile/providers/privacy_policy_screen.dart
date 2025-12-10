import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Text sectionTitle(String text) => Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    Text sectionBody(String text) => Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: AppColors.bodyText,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle('Overview'),
            const SizedBox(height: 8),
            sectionBody(
              'This Privacy Policy explains how Voyzo collects, uses and protects your personal '
                  'information when you use the Voyzo mobile app and related services.',
            ),
            const SizedBox(height: 16),

            sectionTitle('Information We Collect'),
            const SizedBox(height: 8),
            sectionBody(
              'We may collect personal details such as your name, phone number, email address, '
                  'vehicle details, saved addresses and booking history. We also collect basic device '
                  'and usage information to improve app performance.',
            ),
            const SizedBox(height: 16),

            sectionTitle('How We Use Your Information'),
            const SizedBox(height: 8),
            sectionBody(
              'Your information is used to:\n'
                  '• create and manage your Voyzo account\n'
                  '• process bookings and payments\n'
                  '• show nearby vendors and services\n'
                  '• send booking updates, notifications and support messages\n'
                  '• improve our services and user experience',
            ),
            const SizedBox(height: 16),

            sectionTitle('Data Sharing'),
            const SizedBox(height: 8),
            sectionBody(
              'We may share relevant details with service providers and payment partners only for '
                  'fulfilling your bookings. We do not sell your personal data to third parties.',
            ),
            const SizedBox(height: 16),

            sectionTitle('Location Information'),
            const SizedBox(height: 8),
            sectionBody(
              'With your permission, we use your location to show nearby shops and services. '
                  'You can disable location access from your device settings, but some features may '
                  'not work as expected.',
            ),
            const SizedBox(height: 16),

            sectionTitle('Your Choices & Rights'),
            const SizedBox(height: 8),
            sectionBody(
              'You can update profile details, change addresses and manage notification preferences '
                  'from the app. If you wish to delete your account or request data removal, please '
                  'contact our support team.',
            ),
            const SizedBox(height: 16),

            sectionTitle('Contact'),
            const SizedBox(height: 8),
            sectionBody(
              'If you have any questions about this policy or how your data is handled, reach out '
                  'to us through the Support section of the app.',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
