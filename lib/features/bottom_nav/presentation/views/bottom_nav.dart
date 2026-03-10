// ignore_for_file: library_private_types_in_public_api

import 'dart:async';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import '../manger/cubit/bottom_nav_cubit.dart';
import 'package:gyms/core/utils/constants.dart';
import '../../../../core/utils/hex_color.dart';
import '../../../../core/widgets/page_container.dart';
import '../../../../core/widgets/birthday_dialog.dart';
import '../../../auth/login/domain/entities/employee_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class BottomNav extends StatefulWidget {
  final int senderId;

  const BottomNav({super.key, required this.senderId});
  @override
  _BottomNavState createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav>
    with SingleTickerProviderStateMixin {
  // final _autoSizeGroup = AutoSizeGroup();
  late AnimationController _animationController;
  late Animation<double> _animation;
  late CurvedAnimation _curve;
  final _iconPathList = <String?>[
    'assets/images/group_1037.png',
    'assets/images/mail_icon.png',
    'assets/images/icon_feather_info.png',
    null, // Store icon will use Material Icons
  ];
  final _iconDataList = <IconData?>[
    null,
    null,
    null,
    Icons.store, // Store icon for "عن التطبيق"
  ];
  final iconToolTipMessage = <String>[
    'المزيد',
    'رسائل',
    'استعلامات',
    'المتجر',
  ];
  @override
  void initState() {
    if (widget.senderId == 1) {
      BlocProvider.of<BottomNavCubit>(context)
          .updateBottomNavIndex(kMessagesView);
    } else {
      BlocProvider.of<BottomNavCubit>(context).updateBottomNavIndex(kHomeViews);
    }
    final systemTheme = SystemUiOverlayStyle.light.copyWith(
      systemNavigationBarColor: HexColor('#373A36'),
      systemNavigationBarIconBrightness: Brightness.light,
    );
    SystemChrome.setSystemUIOverlayStyle(systemTheme);
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _curve = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(
        0.5,
        1.0,
        curve: Curves.fastOutSlowIn,
      ),
    );
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_curve);
    Timer(
        const Duration(
          milliseconds: 1000,
        ), () {
      if (mounted) {
        _animationController.forward();
      }
    });
    
    // Check for birthday after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowBirthdayDialog();
    });
    
    super.initState();
  }
  
  void _checkAndShowBirthdayDialog() {
    try {
      final box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
      final employee = box.get(kEmployeeDataBox);
      
      debugPrint('🎂 Checking birthday - Employee: ${employee != null}');
      debugPrint('🎂 isBirthday value: ${employee?.isBirthday}');
      debugPrint('🎂 birthDate: ${employee?.birthDate}');
      debugPrint('🎂 userName: ${employee?.name}');
      
      if (employee != null && employee.isBirthday == "1") {
        final userName = employee.name ?? '';
        debugPrint('🎂 It\'s birthday! Showing dialog for: $userName');
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            showBirthdayDialog(context, userName);
          }
        });
      } else {
        debugPrint('🎂 Not birthday today or isBirthday != "1"');
      }
    } catch (e) {
      debugPrint('❌ Error checking birthday: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageContainer(child:
        BlocBuilder<BottomNavCubit, BottomNavState>(builder: (context, state) {
      return OrientationBuilder(builder: (context, orientation) {
        return WillPopScope(
          onWillPop: () async {
            // if (BlocProvider.of<BottomNavCubit>(context)
            //     .navigationQueue
            //     .isEmpty) return true;
            // BlocProvider.of<BottomNavCubit>(context).updateBottomNavIndex(
            //     BlocProvider.of<BottomNavCubit>(context).navigationQueue.last);

            BlocProvider.of<BottomNavCubit>(context)
                .updateBottomNavIndex(kHomeViews);

            // BlocProvider.of<BottomNavCubit>(context)
            //     .navigationQueue
            //     .removeLast();
            return false;
          },
          child: Scaffold(
            body: context.watch<BottomNavCubit>().selectedBottomNavScreen,
            floatingActionButton: ScaleTransition(
              scale: _animation,
              child: !BlocProvider.of<BottomNavCubit>(context).drawerIsOpen
                  ? MediaQuery.of(context).viewInsets.bottom != 0
                      ? null
                      : FloatingActionButton(
                          elevation: 10,
                          backgroundColor: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Image.asset('assets/images/home.png',
                                color: context
                                            .watch<BottomNavCubit>()
                                            .bottomNavIndex ==
                                        4
                                    ? kPrimaryColor
                                    : Colors.black),
                          ),
                          onPressed: () {
                            _animationController.reset();
                            _animationController.forward();
                            BlocProvider.of<BottomNavCubit>(context)
                                .updateBottomNavIndex(kHomeViews);
                          },
                        )
                  : const SizedBox(),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: !BlocProvider.of<BottomNavCubit>(context)
                    .drawerIsOpen
                ? Directionality(
                    textDirection: TextDirection.ltr,
                    child: AnimatedBottomNavigationBar.builder(
                        itemCount: _iconPathList.length,
                        tabBuilder: (int index, bool isActive) {
                          final color = isActive ? kPrimaryColor : Colors.black;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Tooltip(
                                message: iconToolTipMessage[index],
                                child: _iconPathList[index] != null
                                    ? Image.asset(
                                        _iconPathList[index]!,
                                        height: orientation == Orientation.portrait
                                            ? 24
                                            : 35,
                                        width: orientation == Orientation.portrait
                                            ? 24
                                            : 35,
                                        color: color,
                                      )
                                    : Icon(
                                        _iconDataList[index],
                                        size: orientation == Orientation.portrait
                                            ? (index == 3 ? 30 : 24) // Larger size for store icon
                                            : (index == 3 ? 42 : 35), // Larger size for store icon
                                        color: color,
                                      ),
                              ),
                              SizedBox(
                                  height: orientation == Orientation.portrait
                                      ? 4
                                      : 12),
                            ],
                          );
                        },
                        backgroundColor: Colors.white,
                        activeIndex:
                            context.watch<BottomNavCubit>().bottomNavIndex,
                        splashColor: kPrimaryColor,
                        notchAndCornersAnimation: _animation,
                        splashSpeedInMilliseconds: 300,
                        notchSmoothness: NotchSmoothness.sharpEdge,
                        gapLocation: GapLocation.center,
                        onTap: (index) {
                          BlocProvider.of<BottomNavCubit>(context)
                              .navigationQueue
                              .addLast(BlocProvider.of<BottomNavCubit>(context)
                                  .bottomNavIndex);
                          BlocProvider.of<BottomNavCubit>(context)
                              .updateBottomNavIndex(index);
                        }),
                  )
                : const SizedBox(),
          ),
        );
      });
    }));
  }
}
