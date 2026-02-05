import 'package:voyzo/Profile/providers/profile_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  late ProfileProvider profileProvider;

  @override
  void initState() {
    Future.delayed(
      Duration.zero,
      () => profileProvider.getFaq(),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    profileProvider = Provider.of<ProfileProvider>(context);
    return ModalProgressHUD(
      inAsyncCall: profileProvider.faqLoading,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50.0,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const GradientAppBar(
          centerTitle: false,
          leading: BackButton(color: Colors.white),
          title: Text(
            'FAQ',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ),
        body: ListView.separated(
          itemCount: profileProvider.faqList.length,
          padding: const EdgeInsets.all(Amount.screenMargin),
          separatorBuilder: (context, index) => const HeightBox(10),
          itemBuilder: (context, index) {
            final faqItem = profileProvider.faqList[index];
            return Card(
              elevation: 3,
              margin: EdgeInsets.zero,
              shape: const RoundedRectangleBorder(
                borderRadius: AppBorderRadius.k12,
              ),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: AppColors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: Amount.screenMargin,
                    vertical: 4,
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  collapsedIconColor: AppColors.subText,
                  iconColor: AppColors.primary,
                  collapsedBackgroundColor: AppColors.white,
                  backgroundColor: AppColors.white,

                  // Custom builder to change color on expansion
                  title: Builder(
                    builder: (context) {
                      final isExpanded = ExpansibleController.of(context).isExpanded;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isExpanded ? AppColors.primary50 : AppColors.white,
                          borderRadius: AppBorderRadius.k08,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                faqItem.question!,
                                softWrap: true,
                                maxLines: null,
                                overflow: TextOverflow.visible,
                                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                      color: isExpanded ? AppColors.primary : AppColors.bodyText,
                                      fontWeight: FontWeight.bold,
                                      overflow: TextOverflow.visible,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(
                        left: Amount.screenMargin,
                        right: Amount.screenMargin,
                        bottom: Amount.screenMargin,
                        top: 8,
                      ),
                      child: Text(
                        faqItem.answer!,
                        softWrap: true,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                              color: AppColors.subText,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                        textAlign: TextAlign.left,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}