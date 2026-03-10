import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/custom_error_widget.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../manager/cubit/shop_cubit.dart';
import 'category_card.dart';

class ShopViewBody extends StatelessWidget {
  const ShopViewBody({super.key});

  IconData _getIconData(String? iconName) {
    if (iconName == null) return Icons.category;
    
    // Handle Bootstrap icon classes (bi bi-xxx)
    String cleanIconName = iconName;
    if (iconName.contains(' ')) {
      final parts = iconName.split(' ');
      if (parts.isNotEmpty) {
        cleanIconName = parts.last;
      }
    }
    if (cleanIconName.startsWith('bi-')) {
      cleanIconName = cleanIconName.substring(3);
    }
    
    switch (cleanIconName) {
      case 'capsule':
        return Icons.medication;
      case 'lightning-fill':
      case 'lightning':
        return Icons.bolt;
      case 'bag-plus':
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'heart-pulse':
      case 'heart':
        return Icons.favorite;
      case 'box-seam':
      case 'box':
        return Icons.inventory_2;
      case 'droplet-half':
      case 'droplet':
      case 'drop':
        return Icons.water_drop;
      case 'battery-charging':
        return Icons.battery_charging_full;
      case 'fire':
      case 'flame':
        return Icons.local_fire_department;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'gift':
        return Icons.card_giftcard;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCubit, ShopState>(
      builder: (context, state) {
        if (state is ShopLoading) {
          return const CustomLoadingWidget();
        } else if (state is ShopError) {
          return CustomErrorWidget(textMessage: state.message);
        } else if (state is ShopSuccess) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: TextField(
                          textDirection: TextDirection.rtl,
                          decoration: InputDecoration(
                            hintText: '... بحث عن المنتجات',
                            hintStyle: TextStyle(
                              color: kTextColorLight,
                              fontSize: 14.sp,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: kTextColorLight,
                              size: 20.sp,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                      // Main Title
                      Text(
                        'اختر طلبك حسب القسم',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 12.h),
                      // Subtitle Line 1
                      Text(
                        'منتجات متكامله لجميع متطلباتك',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: kTextColorLight,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 4.h),
                      // Subtitle Line 2
                      Text(
                        'اختر ، اطلب ، يصلك لباب بيتك',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: kTextColorLight,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
                // Categories Grid
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 16.h,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: state.categories.length,
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return CategoryCard(
                        category: category,
                        icon: _getIconData(category.iconName),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

