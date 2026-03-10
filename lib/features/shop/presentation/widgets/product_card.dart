import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/cubit/cart_cubit.dart';
import '../views/product_detail_view.dart';

class ProductCard extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback? onImageError;

  const ProductCard({
    super.key,
    required this.product,
    this.onImageError,
  });

  String _getBadgeText() {
    switch (product.badge) {
      case 'new':
        return 'منتج جديد';
      case 'special':
        return 'عرض خاص';
      case 'discount':
        return 'خصم';
      default:
        return '';
    }
  }

  Color _getBadgeColor() {
    switch (product.badge) {
      case 'new':
        return Colors.green;
      case 'special':
        return Colors.red;
      case 'discount':
        return Colors.orange;
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Try to get CartCubit from context, if available
        CartCubit? cartCubit;
        try {
          cartCubit = context.read<CartCubit>();
        } catch (e) {
          cartCubit = null;
        }
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailView(
              product: product,
              cartCubit: cartCubit,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Product Image and Badge Section
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                // Background Container for Image
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  margin: EdgeInsets.only(left: 8.w, right: 8.w, top: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[200]!, width: 0.5),
                  ),
                  child: Builder(
                    builder: (context) {
                      final hasValidImage = product.imageUrl != null && 
                                            product.imageUrl!.trim().isNotEmpty && 
                                            !product.imageUrl!.trim().toLowerCase().contains("null") &&
                                            product.imageUrl!.trim().startsWith("http");
                      
                      if (hasValidImage) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrl!.trim(),
                            fit: BoxFit.contain,
                            maxWidthDiskCache: 500,
                            maxHeightDiskCache: 500,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[100],
                            ),
                            errorWidget: (context, url, error) {
                              onImageError?.call();
                              return _buildPlaceholder();
                            },
                          ),
                        );
                      } else {
                        return _buildPlaceholder();
                      }
                    },
                  ),
                ),
                // Badge Overlay
                if (product.badge != null)
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: _getBadgeColor(),
                        borderRadius: BorderRadius.circular(6.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _getBadgeText(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Product Info Section
          Expanded(
            flex: 6,
            child: Padding(
              padding: EdgeInsets.fromLTRB(10.w, 4.h, 10.w, 8.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Name and Description
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        product.nameAr ?? '',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                      if (product.nameEn != null) ...[
                        SizedBox(height: 2.h),
                        Text(
                          product.nameEn!,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: kTextColorLight,
                          ),
                          maxLines: 1,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  
                  // Availability Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: (product.isAvailable ?? true)
                              ? Colors.green[50]
                              : Colors.red[50],
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              (product.isAvailable ?? true) ? 'متوفر' : 'غير متوفر',
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: (product.isAvailable ?? true)
                                    ? Colors.green[700]
                                    : Colors.red[700],
                                fontWeight: FontWeight.bold,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(width: 3.w),
                            Icon(
                              (product.isAvailable ?? true)
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: (product.isAvailable ?? true)
                                  ? Colors.green
                                  : Colors.red,
                              size: 11.sp,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (product.oldPrice != null && product.oldPrice! > 0) ...[
                        Text(
                          'EGP ${product.oldPrice!.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: kTextColorLight,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        SizedBox(width: 6.w),
                      ],
                      Text(
                        'EGP ${product.price?.toStringAsFixed(0) ?? '0'}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                    ],
                  ),

                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (product.isAvailable ?? true)
                          ? () {
                              context.read<CartCubit>().addToCart(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تم إضافة ${product.nameAr ?? 'المنتج'} إلى السلة',
                                    textDirection: TextDirection.rtl,
                                  ),
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: kPrimaryColor,
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 14.sp),
                          SizedBox(width: 4.w),
                          Text(
                            'إضافة للسلة',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 40.sp,
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }
}

