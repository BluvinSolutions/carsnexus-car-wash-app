import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Authentication/provider/auth_provider.dart';
import 'package:voyzo/Routes/routes.dart';

// import your existing screens
import 'edit_profile_screen.dart';
import 'setting_screen.dart';
import 'address_screen.dart';
import 'notification_screen.dart';
import 'payment_screen.dart';
import 'privacy_policy_screen.dart';
import 'faq_screen.dart';
// import your colors if you have them
// adjust path if needed

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TODO: get these from prefs / provider
    const String userName = 'Sankar Rajak';
    const String email = 'sankarrajak1223@gmail.com';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                // backgroundImage: NetworkImage(profileImageUrl),
                child: Text(
                  userName.isNotEmpty ? userName[0] : '?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Account section
          Text('Account', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const EditProfileScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: const Text(
                    'Addresses',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // FIX: Navigate to Address hub screen instead of directly to AddAddressScreen
                  // OLD: onTap: () => _open(context, const AddAddressScreen()),
                  onTap: () => _open(context, const AddressScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text(
                    'Notifications',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const NotificationScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text(
                    'Settings',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const SettingScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payment_outlined),
                  title: const Text(
                    'Payment',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const PaymentScreen(amount: 0, id: 0)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Help & legal
          Text('Help & Legal', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text(
                    'Privacy Policy',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const PrivacyPolicyScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text(
                    'FAQ',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _open(context, const FaqScreen()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Logout
          TextButton.icon(
            onPressed: () {
              // FIX: Show confirmation dialog before logout
              showDialog(
                context: context,
                builder: (BuildContext dialogContext) => AlertDialog(
                  title: const Text('Logout'),
                  // FIX: Make logout dialog content text white for better visibility
                  content: const Text(
                    'Are you sure you want to logout?',
                    style: TextStyle(color: Colors.white),
                  ),
                  actions: [
                    // Cancel Button
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                    // Logout Button
                    TextButton(
                      onPressed: () async {
                        // FIX: Pop the dialog first
                        Navigator.of(dialogContext).pop();
                        
                        // FIX: Get AuthProvider and call logout method
                        final authProvider = context.read<AuthProvider>();
                        await authProvider.logout();
                        
                        // FIX: Navigate to login screen and remove all previous routes
                        if (context.mounted) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            Routes.login,
                            (route) => false, // Remove ALL routes from stack
                          );
                        }
                      },
                      child: Text(
                        'Logout',
                        style: TextStyle(color: Colors.red.shade400),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.logout, color: Colors.red.shade400),
            label: Text(
              'Logout',
              style: TextStyle(color: Colors.red.shade400),
            ),
          ),
        ],
      ),
    );
  }
}
