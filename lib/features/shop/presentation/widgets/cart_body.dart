import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/cubit/cart_cubit.dart';
import 'cart_item_card.dart';

class CartBody extends StatelessWidget {
  const CartBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previousState, currentState) {
        // Always rebuild to ensure prices update when coupon is applied
        return true;
      },
      builder: (context, state) {
        final cartCubit = context.read<CartCubit>();
        final allItems = cartCubit.cartItems;
        
        // Group items by product ID and count quantities
        final Map<String, List<ProductEntity>> groupedItems = {};
        for (var item in allItems) {
          final key = item.id ?? '';
          if (!groupedItems.containsKey(key)) {
            groupedItems[key] = [];
          }
          groupedItems[key]!.add(item);
        }
        
        final itemCount = allItems.length; // Total count including duplicates

        if (allItems.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with gradient
              Container(
                height: 150.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF4A5568),
                      const Color(0xFF2D3748),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'سلة التسوق',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 8.h),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        children: [
                          const TextSpan(text: 'لديك '),
                          TextSpan(
                            text: '0',
                            style: TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(text: ' قطعة في السلة'),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'الرئيسية > المتجر > السلة',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              // Empty Cart Card
              Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Shopping Cart Icon with Pink Background
                            Container(
                              width: 120.w,
                              height: 120.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE5E5),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFE5E5).withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.shopping_cart,
                                size: 60.sp,
                                color: kPrimaryColor,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'السلة فارغة',
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'ابدأ التسوق الآن واختر منتجاتك المفضلة',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: kTextColorLight,
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(height: 32.h),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                                child: Text(
                                  'الذهاب إلى المتجر',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with gradient
              Container(
                height: 150.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF4A5568),
                      const Color(0xFF2D3748),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'سلة التسوق',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 8.h),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        children: [
                          const TextSpan(text: 'لديك '),
                          TextSpan(
                            text: '$itemCount',
                            style: TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(text: ' قطع في السلة'),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'الرئيسية > المتجر > السلة',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(16.w),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 600;
                    
                    if (isMobile) {
                      // Mobile layout - Column
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildProductsSection(context, cartCubit, groupedItems),
                          SizedBox(height: 16.h),
                          _buildOrderSummary(context),
                        ],
                      );
                    } else {
                      // Desktop layout - Row
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildProductsSection(context, cartCubit, groupedItems),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            flex: 1,
                            child: _buildOrderSummary(context),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductsSection(
    BuildContext context,
    CartCubit cartCubit,
    Map<String, List<ProductEntity>> groupedItems,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Empty Cart Button
        Align(
          alignment: Alignment.topRight,
          child: TextButton.icon(
            onPressed: () {
              cartCubit.clearCart();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'تم تفريغ السلة',
                    textDirection: TextDirection.rtl,
                  ),
                  backgroundColor: kPrimaryColor,
                ),
              );
            },
            icon: Icon(
              Icons.delete_outline,
              color: kPrimaryColor,
            ),
            label: Text(
              'تفريغ السلة',
              style: TextStyle(
                color: kPrimaryColor,
                fontSize: 14.sp,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        // Products List
        ...groupedItems.entries.map((entry) {
          final product = entry.value.first;
          final quantity = entry.value.length;
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: CartItemCard(
              product: product,
              initialQuantity: quantity,
              allItems: entry.value,
            ),
          );
        }),
        SizedBox(height: 16.h),
        // Discount Code Section
        _buildDiscountCodeSection(context, cartCubit),
        SizedBox(height: 16.h),
        // Action Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Update cart
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D3748),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'تحديث السلة',
                  style: TextStyle(fontSize: 14.sp),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  side: BorderSide(color: kBorderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'متابعة التسوق',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.black,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDiscountCodeSection(BuildContext context, CartCubit cartCubit) {
    final TextEditingController couponController = TextEditingController();
    
    return BlocListener<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CouponValidated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'تم تفعيل كود الخصم بنجاح',
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (state is CouponValidationFailed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage,
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          final bool isValidating = state is CouponValidating;
          final bool hasCoupon = state is CouponValidated;
          final String? appliedCouponCode = cartCubit.appliedCouponCode;
          
          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'كود الخصم',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    if (hasCoupon)
                      GestureDetector(
                        onTap: () {
                          cartCubit.removeCoupon();
                          couponController.clear();
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close, size: 14.sp, color: Colors.red[700]),
                              SizedBox(width: 4.w),
                              Text(
                                'إزالة',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.red[700],
                                  fontWeight: FontWeight.bold,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                if (hasCoupon) ...[
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700], size: 20.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'كود الخصم "$appliedCouponCode" مفعّل',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: couponController,
                        enabled: !hasCoupon && !isValidating,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: hasCoupon ? appliedCouponCode : 'أدخل كود الخصم',
                          hintStyle: TextStyle(
                            color: kTextColorLight,
                            fontSize: 14.sp,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(color: kBorderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(color: kBorderColor),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(color: Colors.green[300]!),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 12.h,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    ElevatedButton.icon(
                      onPressed: (hasCoupon || isValidating) ? null : () {
                        if (couponController.text.trim().isNotEmpty) {
                          cartCubit.validateCouponCode(couponController.text.trim());
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'يرجى إدخال كود الخصم',
                                textDirection: TextDirection.rtl,
                              ),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasCoupon ? Colors.green : kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      icon: isValidating
                          ? SizedBox(
                              width: 16.w,
                              height: 16.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(hasCoupon ? Icons.check_circle : Icons.check),
                      label: Text(
                        isValidating ? 'جاري التحقق...' : (hasCoupon ? 'مفعّل' : 'تفعيل'),
                        style: TextStyle(fontSize: 14.sp),
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (previousState, currentState) {
        // Listen to state changes
        return true;
      },
      listener: (context, state) {
        // Force rebuild when coupon is validated
        if (state is CouponValidated) {
          print('🔄 CouponValidated state detected - forcing rebuild');
        }
      },
      buildWhen: (previousState, currentState) {
        // Always rebuild to ensure prices update
        // Rebuild when:
        // 1. State type changes (e.g., CouponValidated)
        // 2. Cart items change
        // 3. Coupon state changes
        if (previousState.runtimeType != currentState.runtimeType) {
          return true;
        }
        if (currentState is CouponValidated || previousState is CouponValidated) {
          return true;
        }
        if (currentState is CartUpdated || previousState is CartUpdated) {
          return true;
        }
        return true; // Always rebuild to be safe
      },
      builder: (context, state) {
        final cartCubit = context.read<CartCubit>();
        final subtotal = cartCubit.getSubtotal();
        final discountAmount = cartCubit.getDiscountAmount();
        final totalAfterDiscount = cartCubit.getTotalAfterDiscount();
        final hasCoupon = cartCubit.appliedCoupon != null;
        
        // Debug: Print values to verify they're being calculated
        print('📊 Order Summary - State: ${state.runtimeType}');
        print('📊 Order Summary - Subtotal: $subtotal');
        print('📊 Order Summary - Discount: $discountAmount');
        print('📊 Order Summary - Total After Discount: $totalAfterDiscount');
        print('📊 Order Summary - Has Coupon: $hasCoupon');
        print('📊 Order Summary - Applied Coupon: ${cartCubit.appliedCoupon}');
        
        // Force rebuild if coupon is applied but discount is 0
        if (hasCoupon && discountAmount == 0) {
          print('⚠️ WARNING: Coupon is applied but discount is 0!');
          print('⚠️ Coupon Data: ${cartCubit.appliedCoupon}');
        }
        
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ملخص الطلب',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textDirection: TextDirection.rtl,
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'EGP ${subtotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'إجمالي سلة المشتريات',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: kTextColor,
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              if (hasCoupon && discountAmount > 0) ...[
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '- EGP ${discountAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_offer,
                            size: 16.sp,
                            color: Colors.green,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            cartCubit.getDiscountText().isNotEmpty 
                                ? cartCubit.getDiscountText()
                                : 'الخصم',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: kTextColor,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'شحن مجاني',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'الشحن',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: kTextColor,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                'سيتم تحديث خيارات الشحن أثناء السداد.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: kTextColorLight,
                ),
                textDirection: TextDirection.rtl,
              ),
              SizedBox(height: 16.h),
              Divider(color: kBorderColor),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (hasCoupon && discountAmount > 0)
                          Text(
                            'EGP ${subtotal.toStringAsFixed(2)}',
                            key: ValueKey('subtotal_${subtotal}_${hasCoupon}'),
                            style: TextStyle(
                              fontSize: 14.sp,
                              decoration: TextDecoration.lineThrough,
                              color: kTextColorLight,
                            ),
                          ),
                        Text(
                          'EGP ${totalAfterDiscount.toStringAsFixed(2)}',
                          key: ValueKey('total_${totalAfterDiscount}_${hasCoupon}_${discountAmount}'),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'الإجمالي',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    try {
                      final cartCubit = context.read<CartCubit>();
                      Navigator.pushNamed(
                        context,
                        kCheckoutScreenRoute,
                        arguments: cartCubit,
                      );
                    } catch (e) {
                      Navigator.pushNamed(context, kCheckoutScreenRoute);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  icon: const Icon(Icons.check),
                  label: Text(
                    'التقدم لإتمام الطلب',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'بالضغط على "إتمام الشراء" يمكنك متابعة الطلب.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: kTextColorLight,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        );
      },
    );
  }
}

