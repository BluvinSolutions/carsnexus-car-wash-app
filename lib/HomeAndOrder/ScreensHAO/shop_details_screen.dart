
import 'package:voyzo/HomeAndOrder/model/shop_details_response.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Theme/gradients.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Widgets/shop_package_widget.dart';
import 'package:voyzo/Widgets/gradient_tab_indicator.dart';
import 'package:voyzo/Widgets/gradient_button.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_package_details_screen.dart';


import 'multiple_service_details_screen.dart';
import 'package:voyzo/Profile/providers/bookmark_provider.dart';

class ShopDetailsScreen extends StatefulWidget {
  final int id;

  const ShopDetailsScreen({super.key, required this.id});

  @override
  State<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends State<ShopDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ShopServicesProvider shopServicesProvider;
  late BookmarkProvider bookmarkProvider;
  bool isBookmarked = false;
  bool isBookmarkLoading = false;

  @override
  void initState() {
    shopServicesProvider =
        Provider.of<ShopServicesProvider>(context, listen: false);
    shopServicesProvider.getShop(widget.id);
    shopServicesProvider.shopLoading = true;
    shopServicesProvider.getShopCount();
    shopServicesProvider.shopCountLoading = true;
    bookmarkProvider = Provider.of<BookmarkProvider>(context, listen: false);
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(
            () {
          if (kDebugMode) {
            print("Current Index : " '$_currentIndex');
          }
          setState(() {
            _currentIndex = _tabController.index;
          });
        },
      );
    super.initState();
    
    // Check bookmark status on backend after frame build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prov = context.read<BookmarkProvider>();
      final isBM = await prov.isBookmarked(widget.id);
      if (mounted) setState(() => isBookmarked = isBM);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ShopServiceData> serviceList = [];
  int _currentIndex = 0;

  // Brand colors (Voyzo style) — used inline so visuals match the image.
  final Color _electricIndigo = const Color(0xFF5F27CD);
  final Color _deepViolet = const Color(0xFF3415F7);
  final Color _aquaMint = const Color(0xFF1DD1A1);
  final Color _whiteSmoke = const Color(0xFFF5F5FA);
  final Color _softGray = const Color(0xFFCED5E0);

  // MARK: - Redesigned UI Elements

  Widget _buildShopStats(ShopServicesProvider provider, BuildContext context) {
    if (provider.shopInfo == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: Amount.screenMargin, vertical: 14),
      child: Container(
        decoration: BoxDecoration(
          color: _whiteSmoke,
          borderRadius: AppBorderRadius.k12,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Amount.screenMargin, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                getTranslated(context, LangConst.cars).toString(),
                '${provider.shopInfo!.vehicle!}',
              ),
              _buildStatItem(
                context,
                getTranslated(context, LangConst.bookings).toString(),
                '${provider.shopInfo!.booking!}',
              ),
              _buildStatItem(
                context,
                getTranslated(context, LangConst.review).toString(),
                '${provider.shopInfo!.review!}',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            color: _aquaMint,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const HeightBox(6),
        Text(
          title,
          style: GoogleFonts.poppins(
            color: AppColors.subText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(
      BuildContext context, ShopServiceData shopServiceData) {
    bool isSelected = shopServiceData.isSelected;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Amount.screenMargin),
      child: InkWell(
        onTap: () {
          setState(() {
            shopServiceData.isSelected = !isSelected;
            if (shopServiceData.isSelected) {
              serviceList.add(shopServiceData);
            } else {
              serviceList
                  .removeWhere((element) => element.id == shopServiceData.id);
            }
          });
        },
        borderRadius: AppBorderRadius.k12,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppBorderRadius.k12,
            border: Border.all(
              color: isSelected ? _electricIndigo.withOpacity(0.9) : _softGray.withOpacity(0.6),
              width: isSelected ? 2.2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? _electricIndigo.withOpacity(0.08)
                    : Colors.black.withOpacity(0.03),
                blurRadius: isSelected ? 18 : 8,
                offset: isSelected ? const Offset(0, 8) : const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      shopServiceData.name ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: _deepViolet,
                      ),
                    ),
                  ),
                  const WidthBox(12),
                  Text(
                    '${shopServiceData.currency ?? ''}${shopServiceData.price ?? ''}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: _electricIndigo,
                    ),
                  ),
                ],
              ),
              const HeightBox(8),
              Text(
                shopServiceData.description ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColors.subText,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const HeightBox(12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${shopServiceData.duration ?? 0} Mins',
                    style: GoogleFonts.poppins(
                      color: AppColors.bodyText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        color: isSelected ? _electricIndigo : _softGray.withOpacity(0.9),
                        size: 26,
                      ),
                      const WidthBox(8),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    shopServicesProvider = Provider.of<ShopServicesProvider>(context);

    return ModalProgressHUD(
      inAsyncCall: shopServicesProvider.shopLoading,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50.0,
      ),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: _whiteSmoke,
          body: Consumer<HomeScreenProvider>(
            builder: (context, value, child) {
              if (shopServicesProvider.shopInfo != null &&
                  shopServicesProvider.shopDetails != null) {
                return Column(
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverAppBar(
                            expandedHeight: 240.0,
                            pinned: true,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            automaticallyImplyLeading: false,
                            actions: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8.0, top: 6),
                                child: Consumer<BookmarkProvider>(
                                  builder: (context, prov, child) {
                                    final bool isBM = prov.bookmarkStatus[widget.id] ?? false;
                                    final bool isLoading = prov.toggleLoading[widget.id] ?? false;
                                    return IconButton(
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                              prov.toggleBookmark(widget.id);
                                            },
                                      icon: isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              isBM ? Icons.bookmark : Icons.bookmark_outline,
                                              color: Colors.red,
                                            ),
                                    );
                                  },
                                ),
                              ),
                            ],
                            leading: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                margin: const EdgeInsets.only(
                                    left: Amount.screenMargin,
                                    top: 10,
                                    bottom: 10),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 20,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            flexibleSpace: FlexibleSpaceBar(
                              centerTitle: false,
                              titlePadding: const EdgeInsets.only(
                                  left: Amount.screenMargin,
                                  bottom: 16,
                                  right: Amount.screenMargin),
                              title: Text(
                                shopServicesProvider.shopDetails!.name ??
                                    'Shop Details',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              background: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(24),
                                ),
                                child: Image.asset(
                                  "assets/app/Dummy/portfolio10.png",
                                  fit: BoxFit.cover,
                                ),
                              )

                            ),
                            shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(24),
                                    bottomRight: Radius.circular(24))),
                          ),

                          SliverToBoxAdapter(
                            child:
                            _buildShopStats(shopServicesProvider, context),
                          ),

                          SliverAppBar(
                            pinned: true,
                            toolbarHeight: 72,
                            backgroundColor: _whiteSmoke,
                            elevation: 0,
                            automaticallyImplyLeading: false,
                            flexibleSpace: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: Amount.screenMargin, vertical: 10),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: AppBorderRadius.k12,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 14,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: TabBar(
                                  controller: _tabController,
                                  labelStyle: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  dividerColor: Colors.transparent,
                                  unselectedLabelColor: AppColors.subText,
                                  unselectedLabelStyle: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  labelColor: Colors.white,
                                  indicator: const GradientTabIndicator(
                                    borderRadius: 10,
                                  ),
                                  tabs: [
                                    Tab(
                                      text: getTranslated(
                                          context, LangConst.services)
                                          .toString(),
                                    ),
                                    Tab(
                                      text: getTranslated(
                                          context, LangConst.package)
                                          .toString(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SliverFillRemaining(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                // Services List
                                ListView.separated(
                                  padding: const EdgeInsets.only(
                                      top: 12, bottom: 120),
                                  separatorBuilder: (context, index) =>
                                  const HeightBox(16),
                                  itemBuilder: (context, index) {
                                    final shopDetails = shopServicesProvider
                                        .shopDetails!.serviceData!;
                                    return _buildServiceCard(
                                        context, shopDetails[index]);
                                  },
                                  itemCount:
                                  shopServicesProvider.shopDetails != null
                                      ? shopServicesProvider
                                      .shopDetails!.serviceData!.length
                                      : 0,
                                ),

                                // Packages List
                                ListView.separated(
                                  padding: const EdgeInsets.only(
                                      top: 12, bottom: 120),
                                  separatorBuilder: (context, index) =>
                                  const HeightBox(12),
                                  itemCount: shopServicesProvider
                                      .shopDetails!.packageData!.length,
                                  itemBuilder: (context, index) {
                                    final package = shopServicesProvider
                                        .shopDetails!.packageData![index];

                                    if (shopServicesProvider
                                        .shopDetails!.packageData!.isNotEmpty) {
                                      return InkWell(
                                        onTap: () {
                                          final shopId = shopServicesProvider
                                              .shopDetails!.id!;
                                          final ownerId = shopServicesProvider
                                              .shopDetails!.ownerId!;
                                          final length = package
                                              .packageServiceData!.length;
                                          List<int> tempServiceId = [];
                                          List<String> tempServiceName = [];
                                          for (int i = 0; i < length; i++) {
                                            tempServiceId.add(package
                                                .packageServiceData![i].id!);
                                            tempServiceName.add(package
                                                .packageServiceData![i].name!);
                                          }
                                          final serviceId = tempServiceId;
                                          final serviceName = tempServiceName;
                                          final amount = package.price!;
                                          final duration = package.duration!;
                                          final currency = package.currency!;
                                          Map<String, dynamic> service = {
                                            'shop_id': shopId,
                                            'owner_id': ownerId,
                                            'service': serviceId.join(','),
                                            'isPackage': true,
                                            'amount': amount,
                                            'duration': duration,
                                            'currency': currency,
                                            'length': serviceId.length,
                                          };
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ShopPackageDetailsScreen(
                                                    id: package.id!,
                                                    service: service,
                                                    serviceName: serviceName,
                                                    index: index,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: Amount.screenMargin),
                                          child:
                                          ShopPackageWidget(package: package),
                                        ),
                                      );
                                    }
                                    return Center(
                                      child: Text(
                                        getTranslated(context,
                                            LangConst.thereIsNoPackages)
                                            .toString(),
                                        style: GoogleFonts.poppins(
                                            color: AppColors.subText),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Redesigned Floating Continue Button
                    Consumer(
                      builder: (context, value, child) {
                        // Only show the button on the 'Services' tab (_currentIndex == 0) and if services are selected.
                        if (serviceList.isEmpty || _currentIndex == 1) {
                          return const SizedBox.shrink();
                        }

                        // Calculate total amount and duration for display
                        int totalAmount = serviceList.fold(0, (sum,
                            item) => sum + (item.price ?? 0));
                        String? currency = shopServicesProvider.shopDetails!
                            .serviceData!.first.currency;

                        return Container(
                          // Padding only on sides and bottom for a floating effect
                          padding: EdgeInsets.fromLTRB(
                            Amount.screenMargin,
                            16,
                            Amount.screenMargin,
                            Amount.screenMargin + MediaQuery.of(context).padding.bottom,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 18,
                                offset: const Offset(0, -8),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            height: 52,
                            child: GradientButton(
                              text: 'Continue (${serviceList.length} Selected)',
                              onTap: () {
                                // Logic for navigation (as you had it)
                                final shopId = shopServicesProvider.shopDetails!.id!;
                                final ownerId = shopServicesProvider.shopDetails!.ownerId!;
                                final length = serviceList.length;
                                List<int> tempServiceId = [];
                                List<String> tempServiceName = [];
                                int tempDuration = 0;

                                for (int i = 0; i < length; i++) {
                                  tempServiceId.add(serviceList[i].id!);
                                  tempServiceName.add(serviceList[i].name!);
                                  tempDuration += serviceList[i].duration!;
                                }

                                Map<String, dynamic> service = {
                                  'shop_id': shopId,
                                  'owner_id': ownerId,
                                  'service': tempServiceId.join(','),
                                  'isPackage': false,
                                  'isServicePackage': true,
                                  'amount': totalAmount,
                                  'duration': tempDuration,
                                  'currency': currency,
                                  'length': tempServiceId.length,
                                  'serviceName': tempServiceName,
                                  'totalAmount': totalAmount,
                                };

                                if (kDebugMode) {
                                  print(service);
                                }

                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MultipleServiceDetailsScreen(
                                          service: service,
                                          shopServiceData: serviceList,
                                        ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              }

              return const Center(
                child: SpinKitPulsingGrid(
                  color: AppColors.primary,
                  size: 50.0,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
