import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/services_lists_screen.dart';

// import your screens
import '../HomeAndOrder/ScreensHAO/home_screen.dart';
import '../Marketplace/marketplace_screen.dart';
import '../Support/support_screen.dart';
import '../Profile/profile_screen.dart';
import '../Profile/my_bookings_screen.dart';
// if you have AppColors or theme helpers:

class BottomNavRoot extends StatefulWidget {
  const BottomNavRoot({super.key});

  @override
  State<BottomNavRoot> createState() => _BottomNavRootState();
}

class _BottomNavRootState extends State<BottomNavRoot> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = const [
      HomeScreen(),
      MyBookingsScreen(),
      MarketplaceScreen(),
      SupportScreen(),
      ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Try to use your theme colors if available
    final Color primaryColor =
    // if you have AppColors.primaryColor use that, else:
    // AppColors.primaryColor;
    Theme.of(context).primaryColor;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            label: 'Marketplace',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent_outlined),
            label: 'Support',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                // FIX: Navigate to Quick Services screen instead of newBookings route
                // CONFIRMED: ServiceListScreen displays Quick Services UI with grid of service tiles
                // (Car Wash, Interior Cleaning, Exterior Cleaning, Engine Wash, etc.)
                // OLD: Navigator.pushNamed(context, Routes.newBookings);
                
                // Get all services from the provider to pass to ServiceListScreen
                final shopServicesProvider = context.read<ShopServicesProvider>();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ServiceListScreen(
                      services: shopServicesProvider.services,
                    ),
                  ),
                );
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add_shopping_cart),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
