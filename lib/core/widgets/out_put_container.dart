import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../utils/gaps.dart';

// ignore: must_be_immutable
class OutPutContainer extends StatelessWidget {
  OutPutContainer({
    super.key,
    required this.containerIconPath,
    required this.containerTitle,
    required this.containerWidth,
    required this.containerText,
  });
  double containerWidth;
  String containerText;
  String containerTitle;
  String containerIconPath;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Gaps.hGap10,
              Image.asset(
                containerIconPath,
                color: kPrimaryColor,
                scale: 1.3,
              ),
              Gaps.hGap10,
              Text(
                containerTitle,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Gaps.vGap5,
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: Alignment.centerRight,
            width: containerWidth,
            height: MediaQuery.of(context).size.height * .05,
            decoration: BoxDecoration(
              color: kBackgroundColorLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: kBorderColor,
                width: 1,
              ),
            ),
            child: Text(
              containerText,
              style: const TextStyle(
                color: kTextColorDark,
                overflow: TextOverflow.ellipsis,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
