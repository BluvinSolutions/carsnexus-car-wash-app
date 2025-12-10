import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/Profile/address_screen.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';

class HomeLocationAppBar extends StatelessWidget {
  const HomeLocationAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeScreenProvider>(
      builder: (context, homeScreenProvider, child) {
        return Container(
          color: AppColors.primary50, // Theme-consistent light primary color
          padding: const EdgeInsets.only(
            left: Amount.screenMargin,
            right: Amount.screenMargin,
            top: 24.0,
            bottom: 8.0,
          ),
          child: GestureDetector(
            onTap: () {
              // Navigate to address selection screen
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) => const AddressScreen(),
                    ),
                  )
                  .then((_) {
                    // Refresh the address list after returning
                    homeScreenProvider.showAddress();
                  });
            },
            child: Row(
              children: [
                // Left side: Location pin and label
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // "Home ▾" or address type
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 18,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${homeScreenProvider.currentAddressType} ▾',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Address line - truncated with ellipsis (CRITICAL: must ellipsis overflow)
                      Text(
                        homeScreenProvider.currentAddressSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).primaryColor.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Right side: User avatar with first letter
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _getFirstLetter(),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getFirstLetter() {
    final fullName = SharedPreferenceUtil.getString(PrefKey.fullName);
    if (fullName.isNotEmpty) {
      return fullName[0].toUpperCase();
    }
    return 'A';
  }
}

