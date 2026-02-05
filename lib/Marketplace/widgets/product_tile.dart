import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Marketplace/models/product.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/hoverable.dart';
import 'product_image.dart';
import 'product_price.dart';
import 'buttons/wishlist_button.dart';
import 'buttons/add_to_cart_button.dart';
import 'buttons/move_to_cart_button.dart';
import 'buttons/remove_button.dart';
import 'controls/quantity_controls.dart';

/// Layout orientation for ProductTile widget
enum ProductTileLayout {
  vertical,   // Grid layout: image on top, info below (default)
  horizontal, // List layout: image left, info right (compact)
}

/// Display modes for ProductTile widget
enum ProductTileMode {
  marketplace,
  wishlist,
  cart,
}

/// Reusable product tile widget supporting multiple display modes
class ProductTile extends StatelessWidget {
  // =====================================================
  //                    REQUIRED FIELDS
  // =====================================================

  /// The product data to display
  final Product product;

  /// Display mode determines layout and available actions
  final ProductTileMode mode;

  // =====================================================
  //               OPTIONAL CALLBACKS
  // =====================================================

  /// Called when user taps "Add to Cart" (marketplace mode)
  final VoidCallback? onAddToCart;

  /// Called when user toggles wishlist icon (marketplace mode)
  final VoidCallback? onToggleWishlist;

  /// Called when user taps "Move to Cart" button (wishlist mode)
  final VoidCallback? onMoveToCart;

  /// Called when user taps "Remove" button (wishlist mode)
  final VoidCallback? onRemove;

  /// Called when user changes quantity (cart mode)
  /// Parameter: new quantity value
  final Function(int)? onQuantityChanged;

  // =====================================================
  //            OPTIONAL DISPLAY CONFIGURATION
  // =====================================================

  /// Whether product is currently wishlisted (marketplace mode)
  /// Used to determine heart icon state (filled/outline)
  final bool? isWishlisted;

  /// Current quantity in cart (cart mode)
  /// Used to display quantity value and initialize controls
  final int? currentQuantity;

  /// Optional onTap handler (e.g., navigate to detail screen)
  final VoidCallback? onTap;

  /// Layout orientation for tile display
  /// Vertical: image on top, info below (grid/card layout)
  /// Horizontal: image left, info right (list/compact layout)
  /// Default: vertical
  final ProductTileLayout layout;

  // =====================================================
  //                  CONSTRUCTOR
  // =====================================================

  const ProductTile({
    super.key,
    required this.product,
    required this.mode,
    this.onAddToCart,
    this.onToggleWishlist,
    this.onMoveToCart,
    this.onRemove,
    this.onQuantityChanged,
    this.isWishlisted,
    this.currentQuantity,
    this.layout = ProductTileLayout.vertical,
    this.onTap,
  });

  // =====================================================
  //                    BUILD METHOD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    // Build inner content first, then wrap with optional tap handler
    Widget content;

    if (layout == ProductTileLayout.vertical) {
      // Wrap with hoverable to add desktop elevation and pressable scaling
      content = Hoverable(
        borderRadius: BorderRadius.circular(16),
        baseShadow: AppShadows.shadow1,
        hoverShadow: AppShadows.shadow3,
        child: Card(
          elevation: 0,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: _buildVertical(),
        ),
      );
    } else {
      content = Hoverable(
        borderRadius: BorderRadius.circular(14),
        baseShadow: AppShadows.shadow1,
        hoverShadow: AppShadows.shadow3,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.strokeVariant, width: 1),
            boxShadow: AppShadows.shadow1,
          ),
          child: _buildHorizontal(),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: content,
    );
  }

  // =====================================================
  //                 LAYOUT BUILDERS
  // =====================================================

  /// Vertical layout: image on top, info below (grid/card)
  Widget _buildVertical() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ================================================================
        //                        PRODUCT IMAGE
        // ================================================================
        Expanded(
          child: ProductImage(imageUrl: product.image),
        ),

        // ================================================================
        //                    PRODUCT INFO & ACTIONS
        // ================================================================
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Typographies.textTheme.titleSmall!.copyWith(
                  color: AppColors.bodyText,
                ),
              ),
              const SizedBox(height: 6),

              // Price
              ProductPrice(price: product.finalPrice),
              const SizedBox(height: 4),

              // Estimated delivery date
              Text(
                'Delivery by ${product.estimatedDate}',
                style: Typographies.textTheme.bodySmall!.copyWith(
                  color: AppColors.subText,
                ),
              ),
              const SizedBox(height: 8),

              // Mode-specific action row
              _buildActionRow(),
            ],
          ),
        ),
      ],
    );
  }

  /// Horizontal layout: image left, info right (list/compact)
  Widget _buildHorizontal() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ================================================================
          //                    PRODUCT IMAGE (FIXED SIZE)
          // ================================================================
          SizedBox(
            width: 80,
            height: 80,
            child: ProductImage(imageUrl: product.image),
          ),
          const SizedBox(width: 12),

          // ================================================================
          //                  PRODUCT INFO & ACTIONS
          // ================================================================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Typographies.textTheme.titleSmall!.copyWith(
                    color: AppColors.bodyText,
                  ),
                ),
                const SizedBox(height: 4),

                // Price
                ProductPrice(price: product.finalPrice),
                const SizedBox(height: 4),

                // Estimated delivery date
                Text(
                  'Delivery by ${product.estimatedDate}',
                  style: Typographies.textTheme.bodySmall!.copyWith(
                    color: AppColors.subText,
                  ),
                ),
                const SizedBox(height: 8),

                // Mode-specific action row
                _buildActionRow(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  //                   PRIVATE HELPERS
  // =====================================================

  /// Build the action row based on display mode
  Widget _buildActionRow() {
    switch (mode) {
      case ProductTileMode.marketplace:
        return _buildMarketplaceActions();
      case ProductTileMode.wishlist:
        return _buildWishlistActions();
      case ProductTileMode.cart:
        return _buildCartActions();
    }
  }

  /// Marketplace mode: wishlist icon + add to cart button
  Widget _buildMarketplaceActions() {
    return Row(
      children: [
        WishlistButton(
          isWishlisted: isWishlisted ?? false,
          onPressed: onToggleWishlist,
        ),
        const SizedBox(width: 4),
        AddToCartButton(
          iconsize: 14,
          onPressed: onAddToCart,
        ),
      ],
    );
  }

  /// Wishlist mode: move to cart + remove buttons
  Widget _buildWishlistActions() {
    return Row(
      children: [
        MoveToCartButton(
          onPressed: onMoveToCart,
        ),
        const SizedBox(width: 6),
        RemoveButton(
          onPressed: onRemove,
        ),
      ],
    );
  }

  /// Cart mode: quantity controls (-, qty, +)
  Widget _buildCartActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        QuantityControls(
          quantity: currentQuantity ?? 1,
          onDecrement: (currentQuantity ?? 1) > 1
              ? () => onQuantityChanged?.call((currentQuantity ?? 1) - 1)
              : null,
          onIncrement: () => onQuantityChanged?.call((currentQuantity ?? 1) + 1),
        ),
        RemoveButton(
          onPressed: onRemove,
        ),
      ],
    );
  }
}
