import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/services_lists_screen.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_details_screen.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_list_screen.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/service_category_detail/service_category_detail_screen.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/search_services_screen.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/widgets/home_ads_banner.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/widgets/home_appbar_shimmer.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/Localization/localization_constant.dart';
// import 'package:voyzo/Profile/custom_drawer.dart'; // Drawer feature disabled
import 'package:voyzo/Profile/providers/profile_provider.dart';
import 'package:voyzo/Profile/address_screen.dart';
import 'package:voyzo/Profile/user_info.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Theme/gradients.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Widgets/shop_list_tile_widget.dart';
import 'package:voyzo/Widgets/gradient_button.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/widgets/home_shimmer_skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>(); // Drawer feature disabled

  late ShopServicesProvider shopServicesProvider;
  late ProfileProvider profileProvider;
  late HomeScreenProvider homeScreenProvider;

  final popularServiceCenterController =
  ScrollController(keepScrollOffset: true);

  /// Scroll tracking for location app bar fade/blur animation
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier(0.0);
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    shopServicesProvider = Provider.of<ShopServicesProvider>(context, listen: false);
    shopServicesProvider.homeScreenLoading = true;  // set first
    shopServicesProvider.homeScreen();              // then fetch
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    homeScreenProvider = Provider.of<HomeScreenProvider>(context, listen: false);

    // Add listener for location app bar fade animation
    _scrollController.addListener(() {
      final newOffset = _scrollController.offset;
      if ((newOffset - _scrollOffsetNotifier.value).abs() > 4.0) {
        _scrollOffsetNotifier.value = newOffset;
      }
    });

    // Load home screen data
    shopServicesProvider.homeScreen();
    shopServicesProvider.homeScreenLoading = true;

    // Load addresses after first frame and set first address as selected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeScreenProvider.showAddress().then((_) {
        if (homeScreenProvider.addressList.isNotEmpty &&
            homeScreenProvider.selectedAddress == null) {
          homeScreenProvider.selectedAddress =
              homeScreenProvider.addressList.first;
          homeScreenProvider.notifyListeners();
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    popularServiceCenterController.dispose();
    super.dispose();
  }

  Future<void> _refreshHome() async {
    shopServicesProvider.homeScreenLoading = true;
    setState(() {});
    await Future.wait([
      shopServicesProvider.homeScreen(),
      homeScreenProvider.showAddress(),
    ]);
    shopServicesProvider.homeScreenLoading = false;
    setState(() {});
  }

  void navigateToShopDetails(int id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ShopDetailsScreen(
          id: id,
        ),
      ),
    );
  }

  /// Builds the animated location app bar with fade/blur effect on scroll
  static const double _locationBarMaxHeight = 80.0; // adjust as needed

  Widget _buildAnimatedLocationAppBar() {
    return ValueListenableBuilder<double>(
      valueListenable: _scrollOffsetNotifier,
      builder: (context, offset, _) {
        final opacity = (1.0 - (offset / 120.0)).clamp(0.0, 1.0);
        final blur = (1.0 - opacity) * 4.0;
        final height = _locationBarMaxHeight * opacity;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: height,
          child: height < 48.0
              ? const SizedBox.shrink()
              : BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: AnimatedOpacity(
              opacity: opacity,
              duration: const Duration(milliseconds: 80),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppGradients.primaryAppBar,
                ),
                child: Builder(builder: (context) {
                final homeProv = Provider.of<HomeScreenProvider>(context);
                final profileImage =
                SharedPreferenceUtil.getString(PrefKey.profileImage);
                final fullName =
                SharedPreferenceUtil.getString(PrefKey.fullName);

                return Container(
                  decoration: const BoxDecoration(
                    gradient: AppGradients.primaryAppBar,
                  ),
                  height: height,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Amount.screenMargin,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context)
                          .push(
                        MaterialPageRoute(
                          builder: (_) => const AddressScreen(),
                        ),
                      )
                          .then((_) {
                        homeProv.showAddress();
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${homeProv.currentAddressType} ▾',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                homeProv.currentAddressSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const UserInfoScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: profileImage.isNotEmpty
                                  ? ClipOval(
                                child: Image.network(
                                  profileImage,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                ),
                              )
                                  : Text(
                                fullName.isNotEmpty
                                    ? fullName[0].toUpperCase()
                                    : 'A',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    shopServicesProvider = Provider.of<ShopServicesProvider>(
      context,
    );
    profileProvider = Provider.of<ProfileProvider>(
      context,
    );
    final orientation = MediaQuery.of(context).orientation;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // key: scaffoldKey, // Drawer feature disabled
      backgroundColor: AppColors.white,
      // drawer: const CustomDrawer(),

      body: Column(
        children: [
          /// Home Location App Bar with fade/blur animation on scroll
          shopServicesProvider.homeScreenLoading
              ? const HomeAppBarShimmer()
              : RepaintBoundary(child: _buildAnimatedLocationAppBar()),


          /// Expanded body with scrollable content
          Expanded(
            child: shopServicesProvider.homeScreenLoading
                ? const HomeShimmerSkeleton()
                : RefreshIndicator(
              onRefresh: _refreshHome,
              child: RepaintBoundary(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(
                      bottom: Amount.screenMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ///search TextField
                      Padding(
                        padding: const EdgeInsets.only(
                          top: Amount.screenMargin,
                          left: Amount.screenMargin,
                          right: Amount.screenMargin,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                const SearchServicesScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color:
                              const Color(0xffCED5E0).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(40.0),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.1),
                                  spreadRadius: 0,
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search,
                                    color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    getTranslated(context,
                                        LangConst.searchFieldLabelText)
                                        .toString(),
                                    style: GoogleFonts.poppins(
                                      color: AppColors.subText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      ///service text
                      Padding(
                        padding: const EdgeInsets.only(
                          left: Amount.screenMargin,
                          right: Amount.screenMargin,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              getTranslated(context, LangConst.services)
                                  .toString(),
                              style: GoogleFonts.poppins(
                                color: AppColors.accent,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: TextButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => ServiceListScreen(
                                        services:
                                        shopServicesProvider.services,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.arrow_forward_ios,
                                    size: 14, color: AppColors.primary),
                                label: Text(
                                  getTranslated(context,
                                      LangConst.seeMore)
                                      .toString(),
                                  style: GoogleFonts.poppins(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ButtonStyle(
                                  padding:
                                  WidgetStateProperty.all(EdgeInsets.zero),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      ///service List / Quick Services
                      GridView.builder(
                        padding: const EdgeInsets.only(
                          left: Amount.screenMargin,
                          right: Amount.screenMargin,
                        ),
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12.0,
                          mainAxisSpacing: 12.0,
                          childAspectRatio:
                          (orientation == Orientation.portrait)
                              ? 0.8
                              : 1,
                        ),
                        itemCount: shopServicesProvider.services.length > 8
                            ? 8
                            : shopServicesProvider.services.length,
                        itemBuilder: (context, index) {
                          Services service =
                          shopServicesProvider.services[index];
                          return GestureDetector(
                            onTap: () {
                              final id = service.id;
                              if (id == null) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Service details not available'),
                                  ),
                                );
                                return;
                              }

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ServiceCategoryDetailScreen(
                                        serviceId: id,
                                      ),
                                ),
                              );
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    color:
                                    AppColors.primary.withOpacity(0.1),
                                    child: CachedNetworkImage(
                                      imageUrl: service.imageUri!,
                                      memCacheWidth: 120,
                                      memCacheHeight: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const HeightBox(8),
                                Expanded(
                                  child: Text(
                                    service.name!,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      color:
                                      AppColors.accent.withOpacity(0.8),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),


                      const SizedBox(height: 24),
                      /// 🔥 Home Ads Banner
                      const HomeAdsBanner(),
                      const SizedBox(height: 14),

                      ///Popular Service Centers text
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 24,
                          left: Amount.screenMargin,
                          right: Amount.screenMargin,
                        ),
                        child: Text(
                          getTranslated(context,
                              LangConst.popularServiceCenters)
                              .toString(),
                          style: GoogleFonts.poppins(
                            color: AppColors.accent,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      ///Popular Service Center List
                      SizedBox(
                        height: 250,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ListView.separated(
                            controller: popularServiceCenterController,
                            separatorBuilder: (context, index) =>
                            const WidthBox(8),
                            itemCount:
                            shopServicesProvider.popularServiceCenter.length,
                            keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                            shrinkWrap: true,
                            padding: const EdgeInsets.only(
                                left: Amount.screenMargin,
                                top: Amount.screenMargin,
                                right: 8),
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              PopularServices data = shopServicesProvider
                                  .popularServiceCenter[index];

                              final double cardWidth =
                                  screenWidth - (Amount.screenMargin + 8);

                              // Guard against null id before navigation
                              final shopId = data.id;
                              if (shopId == null) {
                                return const SizedBox.shrink();
                              }

                              // Prefer imageUri then fallback to image and avoid empty URL
                              final imageUrl =
                                  data.imageUri ?? data.image ?? '';

                              return RepaintBoundary(
                                child: InkWell(
                                  onTap: () =>
                                      navigateToShopDetails(shopId),
                                  child: Container(
                                    width: cardWidth,
                                    margin: const EdgeInsets.only(
                                        bottom: 5.0),
                                    decoration: BoxDecoration(
                                      borderRadius: AppBorderRadius.k12,
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withOpacity(0.15),
                                          spreadRadius: 0,
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                          const BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            topRight: Radius.circular(12),
                                          ),
                                          child: imageUrl.isNotEmpty
                                              ? CachedNetworkImage(
                                            imageUrl: imageUrl,
                                            width: double.infinity,
                                            height: 130,
                                            memCacheWidth: 120,
                                            memCacheHeight: 120,
                                            fit: BoxFit.cover,
                                          )
                                              : Container(
                                            width: double.infinity,
                                            height: 130,
                                            color: Colors
                                                .grey.shade200,
                                            child: const Icon(
                                                Icons
                                                    .image_not_supported),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets
                                              .fromLTRB(12.0, 8.0, 12.0, 12.0),
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                data.name ?? 'Service',
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style:
                                                GoogleFonts.poppins(
                                                  fontWeight:
                                                  FontWeight.bold,
                                                  fontSize: 18,
                                                  color: AppColors.accent,
                                                ),
                                              ),
                                              const HeightBox(4),
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                                children: [
                                                  // Rating
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.star_rounded,
                                                        color:
                                                        Color(0xFFFFC107),
                                                        size: 18,
                                                      ),
                                                      const WidthBox(4),
                                                      Text(
                                                        data.avgRating ??
                                                            'N/A',
                                                        style: GoogleFonts.poppins(
                                                            fontWeight:
                                                            FontWeight
                                                                .w600,
                                                            fontSize: 14,
                                                            color: AppColors
                                                                .subText),
                                                      ),
                                                    ],
                                                  ),

                                                  // Book Now Button
                                                  GradientButton(
                                                    text: getTranslated(
                                                        context,
                                                        LangConst.bookNow)
                                                        .toString(),
                                                    onTap: () =>
                                                        navigateToShopDetails(
                                                            shopId),
                                                    borderRadius: 30,
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16,
                                                            vertical: 8),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      ///Best Shops text
                      Padding(
                        padding: const EdgeInsets.only(
                            left: Amount.screenMargin,
                            right: Amount.screenMargin),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              getTranslated(context, LangConst.bestShops)
                                  .toString(),
                              style: GoogleFonts.poppins(
                                color: AppColors.accent,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: TextButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const ShopListScreen(
                                        isBestShop: true,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.arrow_forward_ios,
                                    size: 14, color: AppColors.primary),
                                label: Text(
                                  getTranslated(context,
                                      LangConst.seeMore)
                                      .toString(),
                                  style: GoogleFonts.poppins(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ButtonStyle(
                                  padding:
                                  WidgetStateProperty.all(EdgeInsets.zero),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      ///Best Shop List
                      ListView.separated(
                        separatorBuilder: (context, index) =>
                        const HeightBox(15),
                        itemCount: shopServicesProvider.bestShops.length > 4
                            ? 4
                            : shopServicesProvider.bestShops.length,
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(
                            left: Amount.screenMargin,
                            right: Amount.screenMargin),
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          BestShops data =
                          shopServicesProvider.bestShops[index];
                          return RepaintBoundary(
                            child: Container(
                              margin:
                              const EdgeInsets.only(bottom: 8.0),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius:
                                BorderRadius.circular(12.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: ShopListTileWidget(items: data),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
