import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../../core/utils/constants.dart';

class SettingRowItem extends StatefulWidget {
  final String text;
  final String? path;
  final IconData? icon;
  final VoidCallback function;
  final int index;

  const SettingRowItem({
    super.key,
    required this.text,
    this.path,
    this.icon,
    required this.function,
    required this.index,
  }) : assert(path != null || icon != null, 'Either path or icon must be provided');

  @override
  State<SettingRowItem> createState() => _SettingRowItemState();
}

class _SettingRowItemState extends State<SettingRowItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInLeft(
      delay: Duration(milliseconds: widget.index * 40),
      duration: const Duration(milliseconds: 300),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 6.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: const Color(0xFFE5E7EB).withOpacity(0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.function,
              onTapDown: (_) => _animationController.forward(),
              onTapUp: (_) => _animationController.reverse(),
              onTapCancel: () => _animationController.reverse(),
              borderRadius: BorderRadius.circular(14.r),
              splashColor: kPrimaryColor.withOpacity(0.1),
              highlightColor: kPrimaryColor.withOpacity(0.05),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  children: [
                    // Icon Container
                    Container(
                      width: 38.w,
                      height: 38.h,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            kPrimaryColor.withOpacity(0.35),
                            kPrimaryColor.withOpacity(0.45),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: widget.path != null
                            ? (widget.path!.endsWith('.svg')
                                ? SvgPicture.asset(
                                    widget.path!,
                                    width: 20.sp,
                                    height: 20.sp,
                                    color: kPrimaryColor,
                                  )
                                : Image.asset(
                                    widget.path!,
                                    width: 20.sp,
                                    height: 20.sp,
                                    color: kPrimaryColor,
                                  ))
                            : Icon(
                                widget.icon,
                                size: 20.sp,
                                color: kPrimaryColor,
                              ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    // Text
                    Expanded(
                      child: Text(
                        widget.text,
                        style: TextStyle(
                          color: const Color(0xFF1F2937),
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Arrow Icon
                    Icon(
                      Icons.arrow_back_ios_new,
                      size: 16.sp,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

