import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/widgets/custom_cached_network_image.dart';
import 'package:gyms/core/widgets/birthday_dialog.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:hive/hive.dart';

class AppBarHome extends StatefulWidget {
  const AppBarHome({
    super.key,
    required this.box,
  });

  final Box<EmployeeEntity> box;

  @override
  State<AppBarHome> createState() => _AppBarHomeState();
}

class _AppBarHomeState extends State<AppBarHome>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employee = widget.box.get(kEmployeeDataBox);
    final userName = employee?.name ?? "المستخدم";
    final userImage = employee?.imgPath ?? "";
    final isBirthday = employee?.isBirthday == "1";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.4),
            kPrimaryColor.withOpacity(0.18),
            kPrimaryColor.withOpacity(0.28),
          ],
          stops: const [0.0, 0.4, 1.0],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                // Profile Image
                Container(
                  width: 45.w,
                  height: 45.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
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
                  child: ClipOval(
                    child: userImage.isNotEmpty
                        ? CustomCashedNetworkImage(
                            imageUrl: userImage,
                            width: 45.w,
                            height: 45.w,
                          )
                        : Icon(
                            Icons.person_rounded,
                            size: 22.sp,
                            color: kPrimaryColor,
                          ),
                  ),
                ),
                SizedBox(width: 12.w),
                // Welcome Text
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                          "مرحباً",
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: kTextColorDark.withOpacity(0.6),
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          userName,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: kTextColorDark,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          if (isBirthday) ...[
            GestureDetector(
              onTap: () {
                final employee = widget.box.get(kEmployeeDataBox);
                final userName = employee?.name ?? 'المستخدم';
                showBirthdayDialog(context, userName);
              },
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _rotationAnimation.value,
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cake_rounded,
                          color: kPrimaryColor,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 8.w),
          ],
          // Notification Icon
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, kNotificationScreenRoute);
            },
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_outlined,
                color: kPrimaryColor,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
