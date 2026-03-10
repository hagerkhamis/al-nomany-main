import 'package:flutter/material.dart';
import '../../../../../../core/utils/constants.dart';

BoxDecoration formDecoration() {
  return BoxDecoration(
    color: kCardBackgroundColor,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        spreadRadius: 0,
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        spreadRadius: 0,
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
