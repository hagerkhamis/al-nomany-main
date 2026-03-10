import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/widgets/custom_loading_widget.dart';
import 'package:gyms/features/shop/presentation/manager/cubit/shop_cubit.dart';
import 'package:gyms/features/shop/presentation/manager/cubit/cart_cubit.dart';
import 'package:gyms/features/shop/presentation/views/category_products_view.dart';

class ShopHomeSection extends StatelessWidget {
  const ShopHomeSection({super.key});

  IconData _getIconData(String? iconName) {
    if (iconName == null) return Icons.category;
    String cleanIconName = iconName;
    if (iconName.contains(' ')) {
      final parts = iconName.split(' ');
      if (parts.isNotEmpty) cleanIconName = parts.last;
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

  Color _getIconColor(String? iconName) {
    return kPrimaryColor;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCubit, ShopState>(
      builder: (context, state) {
        if (state is ShopLoading) {
          return SizedBox(
            height: 220.h,
            child: const Center(child: CustomLoadingWidget()),
          );
        } else if (state is ShopSuccess) {
          if (state.categories.isEmpty) {
            return const SizedBox.shrink();
          }
          return SizedBox(
            height: 220.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: state.categories.length,
              itemBuilder: (context, index) {
                final category = state.categories[index];
                return Padding(
                  padding: EdgeInsets.only(right: 14.w, bottom: 10.h),
                  child: GestureDetector(
                    onTap: () {
                      CartCubit? cartCubit;
                      try {
                        cartCubit = context.read<CartCubit>();
                      } catch (e) {
                        cartCubit = null;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryProductsView(
                            category: category,
                            cartCubit: cartCubit,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 155.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 12,
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20.r),
                                topRight: Radius.circular(20.r),
                              ),
                              child: Stack(
                                children: [
                                  if (category.imageUrl != null && category.imageUrl!.isNotEmpty)
                                    CachedNetworkImage(
                                      imageUrl: category.imageUrl!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                      placeholder: (context, url) => Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white24,
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          _buildPlaceholder(category.iconName),
                                    )
                                  else
                                    _buildPlaceholder(category.iconName),
                                  // Gradient overlay
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withAlpha(20),
                                          Colors.black.withAlpha(150),
                                        ],
                                        stops: const [0.0, 0.6, 1.0],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10.h,
                                    left: 0,
                                    right: 0,
                                    child: Text(
                                      category.nameAr ?? '',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 7,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 8.h),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.nameAr ?? '',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: kTextColorDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                  ),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          category.nameAr ?? '',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            color: kTextColorLight,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection: TextDirection.rtl,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        _getIconData(category.iconName),
                                        color: _getIconColor(category.iconName),
                                        size: 14.sp,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildPlaceholder(String? iconName) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _getIconData(iconName),
          color: Colors.white.withOpacity(0.4),
          size: 40.sp,
        ),
      ),
    );
  }
}
