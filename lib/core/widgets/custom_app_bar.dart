import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../features/auth/login/domain/entities/employee_entity.dart';
import '../locale/app_localizations.dart';
import '../utils/constants.dart';
import 'custom_cached_network_image.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({
    super.key,
    this.icon = const Icon(Icons.notifications_none_sharp),
  });

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

    return AppBar(
        elevation: 0,
        backgroundColor: kCardBackgroundColor,
        shadowColor: Colors.black.withOpacity(0.05),
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Container(
              decoration: BoxDecoration(
                color: kBackgroundColorLight,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: icon,
                color: kTextColorDark,
                iconSize: 22,
              ),
            ),
          )
        ],
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, kPersonalAccountScreenRoute);
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: kBorderColor,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40.0),
                child: CustomCashedNetworkImage(
                  imageUrl: box.get(kEmployeeDataBox) != null
                      ? box.get(kEmployeeDataBox)!.imgPath!
                      : "",
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.translate("welcome")!,
              style: const TextStyle(
                color: kTextColorLight,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              box.get(kEmployeeDataBox) != null
                  ? box.get(kEmployeeDataBox)!.name!
                  : " ",
              style: const TextStyle(
                color: kTextColorDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ));
  }
}
