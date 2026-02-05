import 'package:voyzo/HomeAndOrder/ScreensHAO/add_car_screen.dart';
import 'package:voyzo/HomeAndOrder/provider/car_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Widgets/select_car_list_tile.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Widgets/gradient_button.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'booking_details_screen.dart'; // Import Google Fonts

class SelectCarScreen extends StatefulWidget {
  final Map<String, dynamic> service;
  final List<String>? serviceName;

  const SelectCarScreen({super.key, required this.service, this.serviceName});

  @override
  State<SelectCarScreen> createState() => _SelectCarScreenState();
}

class _SelectCarScreenState extends State<SelectCarScreen> {
  // NOTE: Initial index set to 0 to automatically select the first car if available
  int _selectedCarIndex = 0;

  late CarScreenProvider carScreenProvider;

  @override
  void initState() {
    carScreenProvider = Provider.of<CarScreenProvider>(context, listen: false);
    carScreenProvider.showVehicles();
    carScreenProvider.vehicalLoading = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    carScreenProvider = Provider.of<CarScreenProvider>(context);
    return ModalProgressHUD(
      inAsyncCall: carScreenProvider.vehicalLoading,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50.0,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background, // Use background for cleaner look
        appBar: GradientAppBar(
          leading: const AppBarBack(),
          title: Text(
            getTranslated(context, LangConst.selectCar).toString(),
          ),
          centerTitle: false,
        ),
        body: Consumer<HomeScreenProvider>(
          builder: (context, value, child) {
            if (carScreenProvider.vehicles.isNotEmpty) {
              return ListView.separated(
                padding: const EdgeInsets.all(Amount.screenMargin),
                separatorBuilder: (context, index) => const HeightBox(15), // Increased spacing
                itemCount: carScreenProvider.vehicles.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> vehicle = {
                    'name': carScreenProvider.vehicles[index].model!.name!,
                    'reg-num': carScreenProvider.vehicles[index].regNumber!,
                    'color': carScreenProvider.vehicles[index].color!,
                  };
                  final vehicleId = carScreenProvider.vehicles[index].id;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCarIndex = index;
                      });
                    },
                    child: Stack(
                      children: [
                        SelectCarListTile(
                          isSelected: _selectedCarIndex == index,
                          vehicle: vehicle,
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) => AlertDialog(
                                  backgroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  title: Text(
                                    'Delete Car',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: AppColors.accent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to delete this car?',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: AppColors.subText,
                                        ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(dialogContext).pop(),
                                      child: const Text(
                                        'Cancel',
                                        style: TextStyle(color: AppColors.subText),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        Navigator.of(dialogContext).pop();
                                        if (vehicleId != null) {
                                          await carScreenProvider.deleteVehicle(vehicleId);
                                          if (mounted) {
                                            setState(() {
                                              if (_selectedCarIndex == index) {
                                                _selectedCarIndex = -1;
                                              }
                                            });
                                          }
                                        }
                                      },
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: AppColors.error),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.red.shade400,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(Amount.screenMargin * 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.directions_car_filled_outlined,
                      size: 60,
                      color: Color(0xffCED5E0),
                    ),
                    const HeightBox(16),
                    Text(
                      getTranslated(context, LangConst.addCar) ?? 'You haven\'t added any cars yet.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColors.subText,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Future.delayed(
              Duration.zero,
                  () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddCarScreen(),
                  ),
                ).then((_) {
                  // Reload vehicles after returning from AddCarScreen
                  carScreenProvider.showVehicles();
                });
              },
            );
          },
          // **Circular, Primary-colored FAB**
          shape: const CircleBorder(),
          backgroundColor: AppColors.primary,
          elevation: 8,
          child: const Icon(
            Icons.add,
            color: AppColors.white, // Ensure icon color is white for contrast
            size: 28,
          ),
        ),

        // MARK: - Redesigned Bottom Navigation Bar / Call to Action
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(
            left: Amount.screenMargin,
            right: Amount.screenMargin,
            bottom: Amount.screenMargin,
            top: 8,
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
            text: getTranslated(context, LangConst.next).toString(),
        height: 55,
        borderRadius: 30,
        onTap: carScreenProvider.vehicles.isEmpty
            ? null
            : () {
          final carName =
          carScreenProvider.vehicles[_selectedCarIndex].model!.name!;
          final vehicalId =
          carScreenProvider.vehicles[_selectedCarIndex].id!;
          final regNum =
          carScreenProvider.vehicles[_selectedCarIndex].regNumber!;
          final carColor =
          carScreenProvider.vehicles[_selectedCarIndex].color!;

          Map<String, dynamic> selectedVehicle = {
            'name': carName,
            'reg-num': regNum,
            'color': carColor,
            'shop_id': widget.service['shop_id'],
            'owner_id': widget.service['owner_id'],
            'service': widget.service['service'],
            'vehicle_id': vehicalId,
            'serviceName': widget.service['serviceName'],
            'isPackage': widget.service['isPackage'],
            'isServicePackage': widget.service['isServicePackage'],
            'amount': widget.service['amount'],
            'duration': widget.service['duration'],
            'currency': widget.service['currency'],
            'length': widget.service['length'],
          };

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => BookingDetailsScreen(
                vehicle: selectedVehicle,
                serviceName: widget.serviceName,
              ),
            ),
          );
        },
      ),

        ),
      ),
    );
  }
}