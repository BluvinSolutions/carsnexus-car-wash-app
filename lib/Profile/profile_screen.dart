import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Authentication/provider/auth_provider.dart';
import 'package:voyzo/Routes/routes.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Profile/providers/profile_provider.dart';

// import your existing screens
import 'edit_profile_screen.dart';
import 'setting_screen.dart';
import 'address_screen.dart';
import 'notification_screen.dart';
import 'privacy_policy_screen.dart';
import 'faq_screen.dart';
import 'bookmarks_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger settings fetch safely after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().getSettings();
    });
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch provider to rebuild when settings are updated
    context.watch<ProfileProvider>();

    final theme = Theme.of(context);

    final String userName =
        SharedPreferenceUtil.getString(PrefKey.fullName);
    final String email = SharedPreferenceUtil.getString(PrefKey.email);

    final profileImage =
        SharedPreferenceUtil.getString(PrefKey.profileImage);

    return Scaffold(
      appBar: const GradientAppBar(
        centerTitle: false,
        leading: SizedBox.shrink(),
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SizedBox(height: 8),

          // Avatar at top (scrolls with content)
          Center(
            child: CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.primary,
              backgroundImage: profileImage.isNotEmpty
                  ? NetworkImage(profileImage)
                  : null,
              child: profileImage.isEmpty
                  ? Text(
                      userName.isNotEmpty ? userName[0] : '?',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 12), // Avatar -> Name

          // Name & Email (centered)
          Column(
            children: [
              Text(
                userName.isNotEmpty ? userName : 'User',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4), // Name -> Email
              Text(
                email.isNotEmpty ? email : '',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.subText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// ACCOUNT SECTION
          _buildSectionTitle(context, 'Account'),
          const SizedBox(height: 8),
          _SectionContainer(
            children: [
              _MenuTile(
                icon: Icons.person_outline,
                title: 'Edit Profile',
                onTap: () => _open(context, const EditProfileScreen()),
              ),
              _MenuTile(
                icon: Icons.home_outlined,
                title: 'Addresses',
                onTap: () => _open(context, const AddressScreen()),
              ),
              _MenuTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () => _open(context, const NotificationScreen()),
              ),
              _MenuTile(
                icon: Icons.bookmark_border,
                title: 'Bookmarks',
                onTap: () => _open(context, const BookmarksScreen()),
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () => _open(context, const SettingScreen()),
              ),
              _MenuTile(
                icon: Icons.payment_outlined,
                title: 'Payment',
                onTap: () => showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('No Booking'),
                    content: const Text(
                      'Open a booking or order to proceed to payment.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                ),
                showDivider: false,
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// HELP & LEGAL
          _buildSectionTitle(context, 'Help & Legal'),
          const SizedBox(height: 8),
          _SectionContainer(
            children: [
              _MenuTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => _open(context, const PrivacyPolicyScreen()),
              ),
              _MenuTile(
                icon: Icons.help_outline,
                title: 'FAQ',
                onTap: () => _open(context, const FaqScreen()),
                showDivider: false,
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// LOGOUT CARD
          Material(
            color: AppColors.white,
            borderRadius: AppBorderRadius.k16,
            elevation: 0.7,
            child: InkWell(
              borderRadius: AppBorderRadius.k16,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext dialogContext) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text(
                      'Are you sure you want to logout?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.of(dialogContext).pop();
                          final authProvider = context.read<AuthProvider>();
                          await authProvider.logout();
                          if (context.mounted) {
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              Routes.login,
                              (route) => false,
                            );
                          }
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: AppColors.error, size: 22),
                    const SizedBox(width: 16),
                    Text(
                      'Logout',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.subText,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
    );
  }
}

/// SECTION CONTAINER
class _SectionContainer extends StatelessWidget {
  final List<Widget> children;

  const _SectionContainer({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppBorderRadius.k16,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

/// MENU TILE
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDivider;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: AppBorderRadius.k16,
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: AppColors.icon, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.icon, size: 20),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            color: AppColors.stroke,
            indent: 56,
          ),
      ],
    );
  }
}
