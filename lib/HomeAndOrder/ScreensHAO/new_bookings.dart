import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/Widgets/shop_list_tile_widget.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';

class NewBookingScreen extends StatefulWidget {
  const NewBookingScreen({super.key});

  @override
  State<NewBookingScreen> createState() => _NewBookingScreen();
}

class _NewBookingScreen extends State<NewBookingScreen> {
  late ShopServicesProvider _provider;
  String _searchQuery = '';
  double _selectedRadius = 10;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of<ShopServicesProvider>(context, listen: false);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await _provider.getShopsForMarketplace(
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        radiusKm: _selectedRadius,
      );
    } catch (e) {
      debugPrint('Marketplace load error: $e');
    }
  }

  /// No longer needed - filtering is done in provider
  List<BestShops> _applyAllFilters() {
    // Return unfiltered list since provider handles filtering
    return _provider.shopList;
  }

  @override
  Widget build(BuildContext context) {
    _provider = Provider.of<ShopServicesProvider>(context);

    final filteredShops = _applyAllFilters();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'New Booking',
          style: GoogleFonts.roboto(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.accent,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primary,
        child: Column(
          children: [
            // ==================== SEARCH BAR ====================
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search shops or address...',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.subText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.subText,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  border: const OutlineInputBorder(
                    borderRadius: AppBorderRadius.k12,
                    borderSide: BorderSide(color: AppColors.stroke),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: AppBorderRadius.k12,
                    borderSide: BorderSide(color: AppColors.stroke),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: AppBorderRadius.k12,
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                  // Trigger provider method to filter with new search query
                  _provider.getShopsForMarketplace(
                    searchQuery: value.isEmpty ? null : value,
                    radiusKm: _selectedRadius,
                  );
                },
              ),
            ),

            // ==================== RADIUS FILTER ====================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const WidthBox(6),
                  Text(
                    'Within',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.bodyText,
                    ),
                  ),
                  const WidthBox(8),
                  DropdownButton<double>(
                    value: _selectedRadius,
                    underline: const SizedBox.shrink(),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 5,
                        child: Text('5 km'),
                      ),
                      DropdownMenuItem(
                        value: 10,
                        child: Text('10 km'),
                      ),
                      DropdownMenuItem(
                        value: 15,
                        child: Text('15 km'),
                      ),
                      DropdownMenuItem(
                        value: 20,
                        child: Text('20 km'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedRadius = value ?? 10);
                      // Trigger provider method with new radius
                      _provider.getShopsForMarketplace(
                        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
                        radiusKm: value ?? 10,
                      );
                    },
                  ),
                ],
              ),
            ),

            const HeightBox(12),

            // ==================== MAIN SHOP LIST ====================
            Expanded(
              child: Consumer<ShopServicesProvider>(
                builder: (context, provider, _) {
                  // Loading State
                  if (provider.loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  // Empty State
                  if (filteredShops.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.store_outlined,
                            size: 64,
                            color: AppColors.subText.withOpacity(0.3),
                          ),
                          const HeightBox(16),
                          Text(
                            _searchQuery.isEmpty
                                ? 'No shops available'
                                : 'No shops match your search',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: AppColors.subText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const HeightBox(8),
                          Text(
                            _searchQuery.isEmpty
                                ? 'Try again later'
                                : 'Try different search terms',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.subText.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Filled List
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: filteredShops.length,
                    separatorBuilder: (_, __) => const HeightBox(12),
                    itemBuilder: (context, index) {
                      final shop = filteredShops[index];
                      return ShopListTileWidget(
                        items: shop,
                        trailingDistance: null, // Can be populated later with distance data
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
