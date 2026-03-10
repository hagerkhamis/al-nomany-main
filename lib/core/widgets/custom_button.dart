import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';

import '../../features/auth/login/domain/entities/employee_entity.dart';
import '../locale/app_localizations.dart';
import '../utils/constants.dart';
import '../utils/functions/registration_alert.dart';

class CustomButton extends StatelessWidget {
  const CustomButton(
      {super.key,
      this.buttonBackGroundColor,
      required this.screenWidth,
      required this.buttonTapHandler,
      required this.buttonText,
      this.haveBorder = false,
      this.onTapAvailable = true,
      this.textColor});
  final double screenWidth;
  final Function buttonTapHandler;
  final String buttonText;
  final Color? buttonBackGroundColor;
  final Color? textColor;

  final bool haveBorder;
  final bool onTapAvailable;

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: () {
        var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

        if (box.get(kEmployeeDataBox) != null ||
            onTapAvailable ||
            box.isNotEmpty) {
          buttonTapHandler();
        } else {
          AlertDialog alert = alertRegistration(
              context,
              AppLocalizations.of(context)!
                  .translate('you_should_login_first')!, () {
            Navigator.pushReplacementNamed(context, kLoginScreenRoute);
          }, "assets/images/should_login.png");

          // show the dialog
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return alert;
            },
          );
        }
      },
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: buttonBackGroundColor == null
              ? LinearGradient(
                  colors: [kPrimaryColorDark, kPrimaryColor],
                  stops: const [0.0, 1.0],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [buttonBackGroundColor!, buttonBackGroundColor!]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (buttonBackGroundColor ?? kPrimaryColor).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: haveBorder == true
              ? Border.all(color: kPrimaryColor, width: 2)
              : null,
        ),
        height: screenSize.height * .06,
        width: screenWidth == 0.0 ? 150.0 : screenWidth,
        child: Text(
          buttonText,
          style: TextStyle(
            fontSize: 15.sp,
            color: textColor ?? Colors.white,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
