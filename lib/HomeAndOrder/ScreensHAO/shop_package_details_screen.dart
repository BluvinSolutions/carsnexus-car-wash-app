
import 'package:voyzo/HomeAndOrder/ScreensHAO/select_car_screen.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Widgets/shop_package_widget.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Widgets/gradient_button.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Theme/gradients.dart'; // Import Google Fonts

class ShopPackageDetailsScreen extends StatefulWidget {
  final int id;
  final int index;
  final Map<String, dynamic> service;
  final List<String>? serviceName;

  const ShopPackageDetailsScreen(
      {super.key,
        required this.id,
        required this.service,
        this.serviceName,
        required this.index});

  @override
  State<ShopPackageDetailsScreen> createState() =>
      _ShopPackageDetailsScreenState();
}

class _ShopPackageDetailsScreenState extends State<ShopPackageDetailsScreen> {
  late HomeScreenProvider homeScreenProvider;
  late ShopServicesProvider shopServicesProvider;

  @override
  void initState() {
    homeScreenProvider =
        Provider.of<HomeScreenProvider>(context, listen: false);
    shopServicesProvider =
        Provider.of<ShopServicesProvider>(context, listen: false);
    homeScreenProvider.showPackageDetails(widget.id);
    homeScreenProvider.packageLoading = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeScreenProvider = Provider.of<HomeScreenProvider>(context);
    return ModalProgressHUD(
      inAsyncCall: homeScreenProvider.packageLoading,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50.0,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background, // Use background color for body
        appBar: AppBar(
          backgroundColor: AppColors.white, // Use white for the AppBar
          elevation: 1, // Subtle shadow
          leading: const AppBarBack(),
          title: Text(
            getTranslated(context, LangConst.packageDetails).toString(),
            style: GoogleFonts.poppins(
              color: AppColors.accent,
              fontWeight: FontWeight.w500,
              fontSize: 20,
            ),
          ),
          centerTitle: false,
        ),
        body: Consumer<HomeScreenProvider>(
          builder: (context, value, child) {
            if (homeScreenProvider.packageData != null &&
                homeScreenProvider.packageLoading == false) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(Amount.screenMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NOTE: ShopPackageWidget needs to be updated separately for design consistency
                    ShopPackageWidget(
                      package: shopServicesProvider
                          .shopDetails!.packageData![widget.index],
                    ),
                    const HeightBox(20), // Increased spacing

                    // Description Title
                    Text(
                      getTranslated(context, LangConst.description).toString(),
                      // **Updated: Poppins font, Accent color, Bold**
                      style: GoogleFonts.poppins(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                      ),
                    ),
                    const HeightBox(12),
                    // Description Body
                    Text(
                      homeScreenProvider.packageData!.description!,
                      // **Updated: Poppins font, SubText color, Improved readability**
                      style: GoogleFonts.poppins(
                        color: AppColors.subText,
                        fontSize: 15,
                        height: 1.5, // Increased line height
                      ),
                      maxLines: 500,
                    ),
                    const HeightBox(20),
                  ],
                ),
              );
            }
            return Center(
              child: Text(
                'There is No Data.',
                style: GoogleFonts.poppins(
                  color: AppColors.subText,
                ),
              ),
            );
          },
        ),

        // MARK: - Redesigned Bottom Navigation Bar / Call to Action
          bottomNavigationBar: SafeArea(
            child: SizedBox(
              height: 70, // **prevents full-screen expansion**
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Amount.screenMargin,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                  child: GradientButton(
                    borderRadius: 30,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
                    text: LangConst.selectCar,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SelectCarScreen(
                            service: widget.service,
                            serviceName: widget.serviceName,
                          ),
                        ),
                      );
                    },
                  ),
              ),
            ),
          ),
      ),
    );
  }
}