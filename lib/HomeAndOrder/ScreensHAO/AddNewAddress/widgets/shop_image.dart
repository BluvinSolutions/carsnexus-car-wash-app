import 'package:flutter/material.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/Theme/colors.dart';

class ShopImage extends StatelessWidget {
  final BestShops shop;

  const ShopImage({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    final imageUrl = shop.imageUri;

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: const Color(0xFF3A3A42),
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Color(0xFF7A7A82),
            size: 32,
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
                ? progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1)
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
              size: 32,
            ),
          ),
        );
      },
    );
  }
}
