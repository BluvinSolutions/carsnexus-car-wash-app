import 'package:flutter/material.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';

class ShopCard extends StatelessWidget {
  final BestShops shop;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget imageWidget;
  final String distanceString;

  const ShopCard({
    super.key,
    required this.shop,
    required this.index,
    required this.isSelected,
    required this.onTap,
    required this.imageWidget,
    required this.distanceString,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 260,
        height: 170,
        margin: EdgeInsets.only(
          left: index == 0 ? 16 : 8,
          right: 8,
        ),
        child: Material(
          elevation: isSelected ? 16 : 10,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          color: const Color.fromARGB(220, 30, 30, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 100,
                width: double.infinity,
                child: imageWidget,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name ?? 'Shop',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    if (shop.address != null && shop.address!.isNotEmpty)
                      Text(
                        shop.address!,
                        style: const TextStyle(
                          color: Color(0xFFB0B0B8),
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Color(0xFFFFC107),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            shop.avgRating ?? '0.0',
                            style: const TextStyle(
                              color: Color(0xFFB0B0B8),
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.location_on,
                            size: 12,
                            color: Color(0xFFB0B0B8),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            distanceString,
                            style: const TextStyle(
                              color: Color(0xFFB0B0B8),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
