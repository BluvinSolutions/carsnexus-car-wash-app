// // import 'package:cached_network_image/cached_network_image.dart';
// // import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
// // import 'package:voyzo/HomeAndOrder/shop_details_screen.dart';
// // import 'package:voyzo/Theme/colors.dart';
// // import 'package:voyzo/Theme/theme.dart';
// // import 'package:voyzo/Widgets/constant_widget.dart';
// // import 'package:flutter/material.dart';
// //
// // class ShopListTileWidget extends StatelessWidget {
// //   final BestShops items;
// //
// //   const ShopListTileWidget({super.key, required this.items});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return InkWell(
// //       onTap: () {
// //         Navigator.of(context).push(
// //           MaterialPageRoute(
// //             builder: (context) => ShopDetailsScreen(
// //               id: items.id!,
// //             ),
// //           ),
// //         );
// //       },
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           ClipRRect(
// //             borderRadius: AppBorderRadius.k08,
// //             child: CachedNetworkImage(
// //               imageUrl: items.imageUri!,
// //               width: 60,
// //               height: 60,
// //               fit: BoxFit.cover,
// //               progressIndicatorBuilder: (context, url, downloadProgress) =>
// //                   CircularProgressIndicator(
// //                 value: downloadProgress.progress,
// //               ),
// //               errorWidget: (context, url, error) => const Icon(Icons.error),
// //             ),
// //           ),
// //           const WidthBox(15),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   items.name!,
// //                   style: Theme.of(context).textTheme.displaySmall!.copyWith(
// //                         fontSize: 16,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                 ),
// //                 Text(
// //                   items.address!,
// //                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(
// //                         color: AppColors.subText,
// //                         fontSize: 14,
// //                       ),
// //                 ),
// //                 Row(
// //                   children: [
// //                     const Icon(
// //                       Icons.star_rounded,
// //                       color: AppColors.warningMedium,
// //                     ),
// //                     const WidthBox(3),
// //                     Text(
// //                       items.avgRating != null ? items.avgRating! : '0.0',
// //                       style: Theme.of(context).textTheme.bodyMedium!.copyWith(
// //                             color: AppColors.subText,
// //                           ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
//
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
// import 'package:voyzo/HomeAndOrder/shop_details_screen.dart';
// import 'package:voyzo/Theme/colors.dart';
// import 'package:voyzo/Theme/theme.dart';
// import 'package:voyzo/Widgets/constant_widget.dart';
// import 'package:flutter/material.dart';
//
// class ShopListTileWidget extends StatelessWidget {
//   final BestShops items;
//
//   const ShopListTileWidget({super.key, required this.items});
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (context) => ShopDetailsScreen(
//               id: items.id!,
//             ),
//           ),
//         );
//       },
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           /// Shop Image
//           ClipRRect(
//             borderRadius: AppBorderRadius.k08,
//             child: CachedNetworkImage(
//               imageUrl: items.imageUri ?? '',
//               width: 60,
//               height: 60,
//               fit: BoxFit.cover,
//               progressIndicatorBuilder: (context, url, downloadProgress) =>
//                   SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       value: downloadProgress.progress,
//                       color: AppColors.primary,
//                     ),
//                   ),
//               errorWidget: (context, url, error) => const Icon(
//                 Icons.error,
//                 color: AppColors.subText,
//               ),
//             ),
//           ),
//
//           const WidthBox(15),
//
//           /// Shop Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   items.name ?? "Unnamed Shop",
//                   style: GoogleFonts.roboto(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.accent,
//                   ),
//                 ),
//
//                 /// ✅ Address — Inter Regular
//                 if (items.address != null && items.address!.isNotEmpty)
//                   Text(
//                     items.address!,
//                     style: GoogleFonts.inter(
//                       fontSize: 14,
//                       color: AppColors.subText,
//                     ),
//                   ),
//
//                 /// ✅ Rating Row — Inter
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.star_rounded,
//                       color: AppColors.warningMedium,
//                       size: 18,
//                     ),
//                     const WidthBox(3),
//                     Text(
//                       items.avgRating ?? '0.0',
//                       style: GoogleFonts.inter(
//                         fontSize: 13,
//                         color: AppColors.subText,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:flutter/material.dart';

import '../HomeAndOrder/ScreensHAO/shop_details_screen.dart';

// INFO: Marketplace shop item uses BestShops model with fields:
// name: String? - Display name of the shop
// address: String? - Full shop address line (used as subtitle)
// imageUri: String? - URL to shop image (cached network image)
// avgRating: String? - Average rating as a string (e.g., "4.5")
// latitude: double? - Shop latitude coordinate (for distance calculation)
// longitude: double? - Shop longitude coordinate (for distance calculation)
// distance: (optional) - Computed distance from current location
class ShopListTileWidget extends StatelessWidget {
  final BestShops items;
  final String? trailingDistance; // NEW: For distance chip

  const ShopListTileWidget({
    super.key,
    required this.items,
    this.trailingDistance,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ShopDetailsScreen(id: items.id!),
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image (prefer imageUri, fallback to image). Show placeholder if empty.
          ClipRRect(
            borderRadius: AppBorderRadius.k08,
            child: Builder(builder: (_) {
              final imageUrl = items.imageUri ?? items.image ?? '';
              return imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 60,
                      height: 60,
                      memCacheWidth: 120,
                      memCacheHeight: 120,
                      fit: BoxFit.cover,
                      progressIndicatorBuilder: (_, __, progress) => SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: progress.progress,
                          color: AppColors.primary,
                        ),
                      ),
                      errorWidget: (_, __, ___) => const Icon(
                        Icons.error,
                        color: AppColors.subText,
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported),
                    );
            }),
          ),

          const WidthBox(15),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  items.name ?? "Unnamed Shop",
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                if (items.address != null && items.address!.isNotEmpty)
                  Text(
                    items.address!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.subText,
                    ),
                  ),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.warningMedium,
                      size: 18,
                    ),
                    const WidthBox(3),
                    Text(
                      items.avgRating ?? '0.0',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // NEW: Distance Chip
          if (trailingDistance != null) ...[
            const WidthBox(8),
            Chip(
              label: Text(
                trailingDistance!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
              backgroundColor: AppColors.primary.withOpacity(0.12),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
          ],
        ],
      ),
    );
  }
}
