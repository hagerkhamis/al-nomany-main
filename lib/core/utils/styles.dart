import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';

abstract class Styles {
  // Display Styles
  static TextStyle style25 = const TextStyle(
    color: kTextColorDark,
    fontSize: 25,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static TextStyle style18 = const TextStyle(
    color: kTextColorDark,
    fontSize: 18,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
  );

  static TextStyle style24 = const TextStyle(
    color: kTextColorDark,
    fontSize: 24,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.3,
  );

  static TextStyle styleBold18 = const TextStyle(
    color: kTextColorDark,
    fontSize: 18,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
  );

  static TextStyle style20 = const TextStyle(
    color: kTextColorDark,
    fontSize: 20,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
  );

  static TextStyle style22 = const TextStyle(
    color: kTextColorDark,
    fontSize: 22,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static TextStyle styleBoldPurple18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: kPrimaryColor,
    fontFamily: 'ElMessiri',
    letterSpacing: 0,
    height: 1.4,
  );

  // Body Text Styles
  static TextStyle bodyText = const TextStyle(
    color: kTextColor,
    fontSize: 14,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle bodyTextBold = const TextStyle(
    color: kTextColorDark,
    fontSize: 14,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w600,
    height: 1.5,
  );

  // Caption Styles
  static TextStyle caption = const TextStyle(
    color: kTextColorLight,
    fontSize: 12,
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.normal,
    height: 1.4,
  );
}
