import 'package:flutter/material.dart';

/// Reusable product image widget with 1:1 aspect ratio
/// Displays network image with fallback icons for null/empty/error cases
class ProductImage extends StatelessWidget {
  /// URL of the product image (can be null or empty)
  final String? imageUrl;

  const ProductImage({
    super.key,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Outer container provides soft shadow while inner ClipRRect preserves rounded corners
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: Colors.grey.shade200,
          width: double.infinity,
          height: double.infinity,
          // ================================================================
          //              IMAGE OR FALLBACK ICON
          // ================================================================
          child: _buildImageContent(),
        ),
      ),
    );
  }

  /// Build image content: network image or fallback icon
  Widget _buildImageContent() {
    // Case 1: No image URL provided or empty string
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Center(
        child: Icon(
          Icons.image,
          size: 32,
          color: Colors.grey.shade400,
        ),
      );
    }

    // Case 2: Image URL provided - attempt to load from network
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      // TODO: Add shimmer loading state here
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        // Placeholder for shimmer or loading indicator
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      // Error fallback: display icon
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey.shade400,
            size: 32,
          ),
        );
      },
    );
  }
}
