import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/features/app_home/presentation/views/widgets/app_bar_home.dart';
import 'package:gyms/features/app_home/presentation/views/widgets/custom_button.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/bottom_nav/presentation/manger/cubit/bottom_nav_cubit.dart';
import 'package:gyms/features/offers/presentation/views/widgets/offers_view_body.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/subscribtions/presentation/manager/ta3mem_cubit/subscribtions_cubit.dart';
import 'package:gyms/features/subscribtions/presentation/views/screens/subscription_tabs_view.dart';
import 'package:hive/hive.dart';
import 'shop_home_section.dart';

import '../../../../../core/utils/gaps.dart';
import '../../manger/ads_cubit/ads_cubit.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    int index = 0;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          AppBarHome(box: box),
          SizedBox(height: 16.h),
          // Navigation Buttons Section (Grid 3x2)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomButton(
                      onTap: () {
                        Navigator.pushNamed(context, kOffersScreenRoute);
                      },
                      label: 'العروض',
                      image: "assets/images/Frame (4).svg",
                      width: 105.w,
                      height: 85.h,
                    ),
                    CustomButton(
                      onTap: () {
                        Navigator.pushNamed(context, kCaptainsScreenRoute);
                      },
                      label: 'المدربين',
                      image: "assets/images/Frame (3).svg",
                      width: 105.w,
                      height: 85.h,
                    ),
                    CustomButton(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MultiBlocProvider(
                              providers: [
                                BlocProvider<SubscribtionsCubit>(
                                  create: (_) => getIt<SubscribtionsCubit>(),
                                ),
                              ],
                              child: const SubscriptionTabsView(),
                            ),
                          ),
                        );
                      },
                      label: 'الإشتراكات',
                      image: "assets/images/Frame (2).svg",
                      width: 105.w,
                      height: 85.h,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomButton(
                      onTap: () {
                        BlocProvider.of<BottomNavCubit>(context)
                            .updateBottomNavIndex(3);
                      },
                      label: 'المتجر',
                      icon: Icons.store,
                      width: 105.w,
                      height: 85.h,
                    ),
                    CustomButton(
                      onTap: () {
                        Navigator.pushNamed(context, kAllInBodyScreenRoute);
                      },
                      label: 'InBody',
                      icon: Icons.analytics_outlined,
                      width: 105.w,
                      height: 85.h,
                    ),
                    CustomButton(
                      onTap: () {
                         Navigator.pushNamed(context, kClassesScreenRoute);
                      },
                      label: 'الكلاسات',
                      image: "assets/images/Frame (5).svg",
                      width: 105.w,
                      height: 85.h,
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          // Shop Header Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'المتجر',
                  style: TextStyle(
                    fontSize: 17.sp,
                    color: kTextColorDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    BlocProvider.of<BottomNavCubit>(context)
                        .updateBottomNavIndex(3);
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      color: kPrimaryColor.withOpacity(0.15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'عرض المزيد',
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Icon(
                          Icons.arrow_back_ios_new,
                          size: 10.sp,
                          color: kPrimaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          // Shop Section
          const ShopHomeSection(),
          SizedBox(height: 20.h),
          // Offers Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ما يميزنا',
                  style: TextStyle(
                    fontSize: 17.sp,
                    color: kTextColorDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                     Navigator.pushNamed(context, kOffersScreenRoute);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      color: kPrimaryColor.withOpacity(0.15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'عرض المزيد',
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Icon(
                          Icons.arrow_back_ios_new,
                          size: 10.sp,
                          color: kPrimaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          const OffersViewBody(home: true),
          SizedBox(height: 100.h),
        ],
      ),
    );
  }

  Container slider(BuildContext context) {
    return Container(
      height: 150,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Image.asset(
        "assets/images/slider.png",
        fit: BoxFit.fill,
      ),
    );
  }
}
