import 'package:flutter/material.dart';
import 'dart:ui';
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

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.78), // translucent “glass”
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.9),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedItemColor: const Color(0xFF006778), // keep app primary
                  unselectedItemColor: Colors.grey.shade500,
                  showUnselectedLabels: true,
                  selectedFontSize: 11,
                  unselectedFontSize: 11,
                  iconSize: 24,

                  // keep existing navigation logic
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      label: "Home",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.event_note_outlined),
                      label: "Bookings",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.storefront_outlined),
                      label: "Marketplace",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.support_agent_outlined),
                      label: "Support",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      label: "Profile",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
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
