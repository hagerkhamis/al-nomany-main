import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'constants.dart';

abstract class Styles {
  static const textStyle18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: kTextColorDark,
    fontFamily: 'ElMessiri',
    letterSpacing: 0,
    height: 1.4,
  );

  static const textStyle20 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: kTextColorDark,
    fontFamily: 'ElMessiri',
    letterSpacing: 0,
    height: 1.4,
  );

  static const textStyle30 = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w900,
    fontFamily: kGtSectraFine,
    letterSpacing: 1.2,
    color: kTextColorDark,
    height: 1.2,
  );

  static const textStyle14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: kTextColor,
    fontFamily: 'ElMessiri',
    letterSpacing: 0,
    height: 1.5,
  );

  static const textStyle16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: kTextColorDark,
    fontFamily: 'ElMessiri',
    letterSpacing: 0,
    height: 1.4,
  );
}

const TextStyle textStyle = TextStyle();
