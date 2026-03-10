import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/cubit/cart_cubit.dart';

class CartItemCard extends StatefulWidget {
  final ProductEntity product;
  final int initialQuantity;
  final List<ProductEntity> allItems;

  const CartItemCard({
    super.key,
    required this.product,
    required this.initialQuantity,
    required this.allItems,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  late TextEditingController _quantityController;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity;
    _quantityController = TextEditingController(text: widget.initialQuantity.toString());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _updateQuantity(int newQuantity) {
    if (newQuantity < 0) newQuantity = 0;
    
    final cartCubit = context.read<CartCubit>();
    final currentQuantity = widget.allItems.length;
    
    if (newQuantity == 0) {
      // Remove all instances of this product
      for (var item in widget.allItems) {
        cartCubit.removeFromCart(item);
      }
    } else if (newQuantity > currentQuantity) {
      // Add more items
      final toAdd = newQuantity - currentQuantity;
      for (int i = 0; i < toAdd; i++) {
        cartCubit.addToCart(widget.product);
      }
    } else if (newQuantity < currentQuantity) {
      // Remove items
      final toRemove = currentQuantity - newQuantity;
      for (int i = 0; i < toRemove; i++) {
        cartCubit.removeFromCart(widget.product);
      }
    }
    
    setState(() {
      _quantity = newQuantity;
      _quantityController.text = newQuantity.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.product.price ?? 0) * _quantity;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 70.w,
            height: 70.h,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: widget.product.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      widget.product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.image,
                        color: Colors.grey[400],
                        size: 28.sp,
                      ),
                    ),
                  )
                : Icon(
                    Icons.image,
                    color: Colors.grey[400],
                    size: 28.sp,
                  ),
          ),
          SizedBox(width: 10.w),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.product.nameAr ?? '',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                  ),
                ),
                if (widget.product.nameEn != null) ...[
                  SizedBox(height: 3.h),
                  Flexible(
                    child: Text(
                      widget.product.nameEn!,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: kTextColorLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                SizedBox(height: 6.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Total Price
                    Flexible(
                      child: Text(
                        'EGP ${total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Price per unit
                    Flexible(
                      child: Text(
                        'EGP ${widget.product.price?.toStringAsFixed(2) ?? '0.00'}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: kTextColor,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                // Quantity and Delete
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Delete button
                    Flexible(
                      child: GestureDetector(
                        onTap: () {
                          final cartCubit = context.read<CartCubit>();
                          for (var item in widget.allItems) {
                            cartCubit.removeFromCart(item);
                          }
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: kPrimaryColor,
                              size: 16.sp,
                            ),
                            SizedBox(width: 3.w),
                            Flexible(
                              child: Text(
                                '0 = حذف',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: kPrimaryColor,
                                ),
                                textDirection: TextDirection.rtl,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Quantity Input
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => _updateQuantity(_quantity - 1),
                          child: Icon(
                            Icons.remove_circle_outline,
                            size: 20.sp,
                            color: kPrimaryColor,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        SizedBox(
                          width: 45.w,
                          child: TextField(
                            controller: _quantityController,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            style: TextStyle(fontSize: 13.sp),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6.r),
                                borderSide: BorderSide(color: kBorderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6.r),
                                borderSide: BorderSide(color: kBorderColor),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 6.h,
                                horizontal: 4.w,
                              ),
                            ),
                            onChanged: (value) {
                              final qty = int.tryParse(value) ?? 1;
                              _updateQuantity(qty);
                            },
                          ),
                        ),
                        SizedBox(width: 6.w),
                        GestureDetector(
                          onTap: () => _updateQuantity(_quantity + 1),
                          child: Icon(
                            Icons.add_circle_outline,
                            size: 20.sp,
                            color: kPrimaryColor,
                          ),
                        ),
                      ],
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
}

