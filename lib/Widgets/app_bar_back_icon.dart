import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:flutter/material.dart';

class AppBarBack extends StatelessWidget {
  final Color iconColor;
  final Color borderColor;
  final Color backgroundColor;

  const AppBarBack({
    super.key,
    this.iconColor = AppColors.white,      // 👈 default (keeps old behavior)
    this.borderColor = AppColors.stroke,   // 👈 default
    this.backgroundColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        margin: const EdgeInsetsDirectional.only(
          start: 8,
          top: 8,
          bottom: 8,
          end: 5,
        ),
        padding: const EdgeInsetsDirectional.only(
          top: 8,
          bottom: 8,
          start: 11,
          end: 5,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppBorderRadius.k10,
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Icon(
          Icons.arrow_back_ios,
          size: 20,
          color: iconColor,
        ),
      ),
    );
  }
}
