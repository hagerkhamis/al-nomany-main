import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/cubit/cart_cubit.dart';

class CheckoutBody extends StatefulWidget {
  const CheckoutBody({super.key});

  @override
  State<CheckoutBody> createState() => _CheckoutBodyState();
}

class _CheckoutBodyState extends State<CheckoutBody> {
  String? selectedPaymentMethod;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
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
        
        final subtotal = cartCubit.getSubtotal();
        final discountAmount = cartCubit.getDiscountAmount();
        final totalAfterDiscount = cartCubit.getTotalAfterDiscount();
        final hasCoupon = cartCubit.appliedCoupon != null;
        
        // Set default payment method
        if (selectedPaymentMethod == null) {
          selectedPaymentMethod = 'cash_on_delivery';
        }

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Order Title
                Text(
                  'طلبك',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: 24.h),
                
                // Products List
                ...groupedItems.entries.map((entry) {
                  final product = entry.value.first;
                  final quantity = entry.value.length;
                  return _buildProductItem(product, quantity);
                }),
                
                SizedBox(height: 24.h),
                
                // Order Summary Box
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'إجمالي سلة المشتريات',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'EGP ${subtotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'المجموع',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: kTextColor,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      
                      // Shipping to Governorates Info
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, size: 18.sp, color: kPrimaryColor),
                                SizedBox(width: 8.w),
                                Text(
                                  'شحن المحافظات',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'يتم تحويل 100 جنيه مقدماً',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: kTextColor,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'رقم التحويل: 03000000000',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: kTextColor,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'إرسال صورة التحويل على واتساب',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: kTextColor,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'نفس الرقم',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: kTextColor,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      
                      // Shipping
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'شحن مجاني',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                          Text(
                            'الشحن',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: kTextColor,
                            ),
                            textDirection: TextDirection.rtl,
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
                    ],
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Payment Method Section
                _buildPaymentMethodSection(),
                
                SizedBox(height: 24.h),
                
                // Total
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'EGP ${totalAfterDiscount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                      Text(
                        'الإجمالي',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Confirm Order Button
                BlocConsumer<CartCubit, CartState>(
                  listener: (context, state) {
                    if (state is OrderProcessed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.message,
                            textDirection: TextDirection.rtl,
                          ),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                      // Navigate back or to order success screen
                      Navigator.of(context).pop();
                    } else if (state is OrderProcessFailed) {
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
                  builder: (context, state) {
                    final isLoading = state is OrderProcessing;
                    
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : () {
                          if (selectedPaymentMethod != null) {
                            cartCubit.processOrder(selectedPaymentMethod!);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'يرجى اختيار طريقة الدفع',
                                  textDirection: TextDirection.rtl,
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLoading ? Colors.grey : kPrimaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 2,
                        ),
                        icon: isLoading 
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.check, size: 24),
                        label: Text(
                          isLoading ? 'جاري المعالجة...' : 'تأكيد الطلب',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 16.h),
                
                // Privacy Policy Note
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    'Your personal data will be used to process your order, support your experience throughout this website, and for other purposes described in our سياسة الخصوصية.',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: kTextColorLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductItem(ProductEntity product, int quantity) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.image_not_supported,
                          color: kTextColorLight,
                          size: 32.sp,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.image_not_supported,
                    color: kTextColorLight,
                    size: 32.sp,
                  ),
          ),
          SizedBox(width: 12.w),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.nameAr ?? product.nameEn ?? 'منتج',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EGP ${(product.price ?? 0).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor,
                      ),
                    ),
                    Text(
                      'الكمية: $quantity',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: kTextColor,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.payment, size: 20.sp, color: kPrimaryColor),
            SizedBox(width: 8.w),
            Text(
              'طريقة الدفع',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
        SizedBox(height: 16.h),
        
        // Vodafone Cash
        _buildPaymentOption(
          'vodafone_cash',
          'فودافون كاش',
          Icons.phone_android,
        ),
        SizedBox(height: 12.h),
        
        // InstaPay
        _buildPaymentOption(
          'instapay',
          'انستاباي',
          Icons.credit_card,
        ),
        SizedBox(height: 12.h),
        
        // Cash on Delivery
        _buildPaymentOption(
          'cash_on_delivery',
          'الدفع نقداً عند الاستلام',
          null,
        ),
        
        // Governorates Shipping Info (shown when cash on delivery is selected)
        if (selectedPaymentMethod == 'cash_on_delivery') ...[
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18.sp, color: Colors.blue[700]),
                    SizedBox(width: 8.w),
                    Text(
                      'شحن المحافظات:',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'يتم تحويل 100 جنيه فودافون كاش مقدماً تأكيد للأوردر تخصم من ثمن الأوردر على الرقم 03000000000 والتأكيد على الواتساب',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.black87,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData? icon) {
    final isSelected = selectedPaymentMethod == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? kPrimaryColor : kBorderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio Button
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? kPrimaryColor : kBorderColor,
                  width: 2,
                ),
                color: isSelected ? kPrimaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 16.sp,
                      color: Colors.white,
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            // Icon (if provided)
            if (icon != null) ...[
              Icon(icon, size: 20.sp, color: kPrimaryColor),
              SizedBox(width: 8.w),
            ],
            // Label
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: Colors.black,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

