import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants.dart';
import '../../../../../core/utils/gaps.dart';

// ignore: must_be_immutable
class CustomSettingRow extends StatelessWidget {
  CustomSettingRow(
      {super.key,
      this.deleteAccountColor,
      this.path,
      this.icon,
      required this.text,
      required this.function})
      : assert(path != null || icon != null, 'Either path or icon must be provided');

  final String text;
  final String? path;
  final IconData? icon;
  final Function function;
  late int? deleteAccountColor;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkWell(
        onTap: () {
          function();
        },
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                path != null
                    ? Image.asset(
                        path!,
                        width: 20.sp,
                        height: 20.sp,
                        color: kSettingIconsColor,
                      )
                    : Icon(
                        icon,
                        size: 20.sp,
                        color: kSettingIconsColor,
                      ),
                Gaps.hGap20,
                Text(
                  text,
                  style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: deleteAccountColor == null
                          ? const Color(0xff707070)
                          : Color(deleteAccountColor!),
                      fontSize: 12.sp),
                ),
              ],
            ),
            Divider(
              thickness: 1,
              color: Colors.grey[300],
            ),
          ],
        ),
      ),
    );
  }
}
