import 'package:flutter/material.dart' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:animate_do/animate_do.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/core/widgets/custom_button.dart';
import 'package:gyms/core/widgets/custom_cached_network_image.dart';
import 'package:gyms/features/personal_account/presentation/manager/cubit/get_profile_cubit.dart';
import 'package:hive/hive.dart';

import '../../../../../core/locale/app_localizations.dart';
import '../../../../../core/utils/constants.dart';
import '../../../../../core/utils/styles2.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import 'custom_setting_row.dart';
import 'setting_card.dart';
import 'setting_row_item.dart';

class _AnimatedLogoutButton extends StatefulWidget {
  final VoidCallback onTap;
  final String text;

  const _AnimatedLogoutButton({
    required this.onTap,
    required this.text,
  });

  @override
  State<_AnimatedLogoutButton> createState() => _AnimatedLogoutButtonState();
}

class _AnimatedLogoutButtonState extends State<_AnimatedLogoutButton>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Container(
                width: double.infinity,
                height: 44.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        kPrimaryColorDark,
                        kPrimaryColor,
                        _pulseAnimation.value * 0.3,
                      )!,
                      Color.lerp(
                        kPrimaryColor,
                        kPrimaryColorLight,
                        _pulseAnimation.value * 0.2,
                      )!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Color.lerp(
                        kPrimaryColor.withOpacity(0.25),
                        kPrimaryColor.withOpacity(0.35),
                        _pulseAnimation.value,
                      )!,
                      blurRadius: 10 + (_pulseAnimation.value * 3),
                      offset: Offset(0, 4 + (_pulseAnimation.value * 2)),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    onTapDown: (_) {
                      setState(() => _isPressed = true);
                      _controller.forward();
                    },
                    onTapUp: (_) {
                      setState(() => _isPressed = false);
                      _controller.reverse();
                    },
                    onTapCancel: () {
                      setState(() => _isPressed = false);
                      _controller.reverse();
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    splashColor: Colors.white.withOpacity(0.2),
                    highlightColor: Colors.white.withOpacity(0.1),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (_pulseAnimation.value * 0.08),
                                child: Icon(
                                  Icons.logout_rounded,
                                  color: Colors.white,
                                  size: 17.sp,
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            widget.text,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PersonalAccountScreenBody extends StatefulWidget {
  const PersonalAccountScreenBody({super.key});

  @override
  State<PersonalAccountScreenBody> createState() => _PersonalAccountScreenBodyState();
}

class _PersonalAccountScreenBodyState extends State<PersonalAccountScreenBody> {
  var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onInit();
    });
  }

  void _onInit() {
    final employee = box.get(kEmployeeDataBox);
    debugPrint('🔵 PersonalAccountScreenBody - employee: ${employee != null}');
    debugPrint('🔵 PersonalAccountScreenBody - memId: ${employee?.memId}, mCode: ${employee?.mCode}, phone: ${employee?.phone}, name: ${employee?.name}');
    
    if (employee != null) {
      // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
      final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
      debugPrint('🔵 PersonalAccountScreenBody - Calling getProfile with userId: $userId');
      BlocProvider.of<GetProfileCubit>(context, listen: false).getProfile(userId);
    } else {
      debugPrint('⚠️ PersonalAccountScreenBody - Employee is null');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeNullable = AppLocalizations.of(context);
    final locale = localeNullable ?? AppLocalizations(const Locale('ar'));
    final employee = box.get(kEmployeeDataBox);

    return BlocListener<GetProfileCubit, GetProfileState>(
      listener: (context, state) {
        if (state is GetProfileSuccessful) {
          // Save employee data to Hive when getProfile succeeds
          debugPrint('🔵 PersonalAccountScreenBody - Saving employee data to Hive');
          debugPrint('🔵 PersonalAccountScreenBody - memId: ${state.data.data.memId}');
          debugPrint('🔵 PersonalAccountScreenBody - mCode: ${state.data.data.mCode}');
          debugPrint('🔵 PersonalAccountScreenBody - phone: ${state.data.data.phone}');
          debugPrint('🔵 PersonalAccountScreenBody - name: ${state.data.data.name}');
          
          // Employee extends EmployeeEntity, so we can save it directly
          box.put(kEmployeeDataBox, state.data.data);
          
          // Verify what was saved
          final savedEmployee = box.get(kEmployeeDataBox);
          debugPrint('🔵 PersonalAccountScreenBody - Saved employee memId: ${savedEmployee?.memId}');
          debugPrint('🔵 PersonalAccountScreenBody - Saved employee mCode: ${savedEmployee?.mCode}');
          debugPrint('🔵 PersonalAccountScreenBody - Saved employee phone: ${savedEmployee?.phone}');
          debugPrint('🔵 PersonalAccountScreenBody - Saved employee name: ${savedEmployee?.name}');
        }
      },
      child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .80,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInDown(
                delay: const Duration(milliseconds: 100),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        kPrimaryColor.withOpacity(0.35),
                        kPrimaryColor.withOpacity(0.15),
                        Colors.white.withOpacity(0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: kPrimaryColor.withOpacity(0.15),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryColor.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, kUpdateProfileScreenRoute);
                        },
                        child: Container(
                          width: 48.sp,
                          height: 48.sp,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                kPrimaryColor.withOpacity(0.35),
                                kPrimaryColor.withOpacity(0.45),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: kPrimaryColor.withOpacity(0.25),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: kPrimaryColor.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: CustomCashedNetworkImage(
                              imageUrl: employee?.imgPath ?? "",
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              locale.translate("welcome") ?? "أهلاً بك",
                              style: TextStyle(
                                color: kTextColorLight,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              employee?.name ?? "المستخدم",
                              style: TextStyle(
                                color: kTextColorDark,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(),
                  ],
                ),
              ),
              ),
              SizedBox(height: 16.h),
              Text(
                locale.translate('setting') ?? "الإعدادات",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 14.h),
              // List of Settings Items (Long and Thin)
              Builder(
                builder: (context) {
                  final settings = [
                    {
                      'text': "الملف الشخصي",
                      'path': 'assets/icon/user_id_icon.png',
                      'route': kProfileScreenRoute,
                    },
                    {
                      'text': "ارسال دعوة",
                      'path': 'assets/icon/user_id_icon.png',
                      'route': kSendInvitationScreenRoute,
                    },
                    {
                      'text': locale.translate('privacy_policy') ?? "سياسة الخصوصية",
                      'path': 'assets/icon/secure_icon.png',
                      'route': kPrivacyAndPolicyScreenRoute,
                    },
                    {
                      'text': "اشتركاتي",
                      'path': 'assets/icon/list_icon.png',
                      'route': kMySubscribtionsScreen,
                    },
                    {
                      'text': "سجل الوقف",
                      'path': 'assets/icon/stop_icon.png',
                      'route': kMemberStopDetailsScreenRoute,
                    },
                    {
                      'text': "سجل النقاط",
                      'path': 'assets/icon/notification_icon.png',
                      'route': kMemberPointsHistoryScreenRoute,
                    },
                    {
                      'text': "عن التطبيق",
                      'path': 'assets/icon/list_icon.png',
                      'route': kAboutAppScreenRoute,
                    },
                    {
                      'text': "التمارين",
                      'path': 'assets/images/Frame (1).svg',
                      'route': kExercisesScreenRoute,
                    },
                    {
                      'text': locale.translate('change_password') ?? "تغيير كلمة المرور",
                      'path': 'assets/icon/lock_icon.png',
                      'route': kChangePasswordScreenRoute,
                    },
                  ];
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: settings.length,
                    itemBuilder: (context, index) {
                      final setting = settings[index];
                      return SettingRowItem(
                        text: setting['text'] as String,
                        path: setting['path'] as String?,
                        icon: setting['icon'] as IconData?,
                        function: () {
                          Navigator.pushNamed(context, setting['route'] as String);
                        },
                        index: index,
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 20.h),
              BlocBuilder<GetProfileCubit, GetProfileState>(
                builder: (context, state) {
                  if (state is getProfileLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (state is GetProfileSuccessful) {
                    return state.data.logoutOption == 1
                        ? _AnimatedLogoutButton(
                            onTap: () {
                              var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
                              box.clear();
                              Navigator.pushReplacementNamed(
                                  context, kLoginScreenRoute);
                            },
                            text: locale.translate('logout') ?? "تسجيل الخروج",
                          )
                        : const SizedBox();
                  }

                  return const SizedBox();
                },
              )
            ],
          ),
        ),
      ),
    ),
    );
  }
}
