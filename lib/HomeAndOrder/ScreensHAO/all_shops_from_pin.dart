import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/HomeAndOrder/provider/location_shop_provider.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';

/// PHASE 3: New screen showing all shops near the selected map pin
/// Reuses LocationShopProvider.nearbyShops data
/// Shows shops in a vertical scrollable list with name, address, rating, distance
class AllShopsFromPinScreen extends StatelessWidget {
  const AllShopsFromPinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocationShopProvider>(context);
    final shops = provider.nearbyShops;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: const AppBarBack(),
        title: const Text('Shops near your location'),
      ),
      body: shops.isEmpty
          ? const Center(child: Text('No shops found near this pin'))
          : ListView.separated(
              itemCount: shops.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final BestShops shop = shops[index];
                return _buildShopListItem(shop);
              },
            ),
    );
  }

  /// Build a single shop list item with image, name, address, rating, and distance
  Widget _buildShopListItem(BestShops shop) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shop image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFFF0F0F0),
            ),
            child: _buildShopImage(shop),
          ),
          const SizedBox(width: 12),
          // Shop info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Shop name
                Text(
                  shop.name ?? 'Shop',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Address
                if (shop.address != null && shop.address!.isNotEmpty)
                  Text(
                    shop.address!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 6),
                // Rating and distance row
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xFFFFC107),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shop.avgRating ?? '0.0',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _getDistanceString(shop),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build shop image with proper error handling
  Widget _buildShopImage(BestShops shop) {
    final imageUrl = shop.imageUri;

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: const Color(0xFF3A3A42),
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Color(0xFF7A7A82),
            size: 24,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: progress.expectedTotalBytes != null
                ? progress.cumulativeBytesLoaded /
                    (progress.expectedTotalBytes ?? 1)
                : null,
            color: AppColors.primary,
          ),
        );
      },
      errorBuilder: (context, error, stack) {
        return Container(
          color: const Color(0xFF3A3A42),
          child: const Center(
            child: Icon(
              Icons.broken_image,
              color: Color(0xFF7A7A82),
              size: 24,
            ),
          ),
        );
      },
    );
  }

  /// Get distance string for display - Default to 0 km if distance is null or invalid
  String _getDistanceString(BestShops shop) {
    final distance = shop.distance ?? 0.0;
    if (distance <= 0) {
      return '0 km';
    }
    return '${distance.toStringAsFixed(1)} km';
  }
}
