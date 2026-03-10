import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../../../../core/utils/constants.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/use_cases/shop_use_case.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final ShopUseCase? shopUseCase;
  
  CartCubit({this.shopUseCase}) : super(CartInitial());

  final List<ProductEntity> _cartItems = [];
  Map<String, dynamic>? _appliedCoupon;
  String? _appliedCouponCode;

  List<ProductEntity> get cartItems => _cartItems;

  int get itemCount => _cartItems.length;
  
  Map<String, dynamic>? get appliedCoupon => _appliedCoupon;
  String? get appliedCouponCode => _appliedCouponCode;

  void addToCart(ProductEntity product) {
    _cartItems.add(product);
    emit(CartUpdated(_cartItems.length));
  }

  void removeFromCart(ProductEntity product) {
    _cartItems.removeWhere((item) => item.id == product.id);
    emit(CartUpdated(_cartItems.length));
  }

  void removeFromCartByIndex(int index) {
    if (index >= 0 && index < _cartItems.length) {
      _cartItems.removeAt(index);
      emit(CartUpdated(_cartItems.length));
    }
  }

  void clearCart() {
    _cartItems.clear();
    _appliedCoupon = null;
    _appliedCouponCode = null;
    emit(CartUpdated(0));
  }

  Future<void> validateCouponCode(String couponCode) async {
    if (shopUseCase == null) {
      emit(CouponValidationFailed(
        errorMessage: "خدمة التحقق من كود الخصم غير متاحة",
        itemCount: _cartItems.length,
      ));
      return;
    }

    if (couponCode.trim().isEmpty) {
      emit(CouponValidationFailed(
        errorMessage: "يرجى إدخال كود الخصم",
        itemCount: _cartItems.length,
      ));
      return;
    }

    emit(const CouponValidating());

    final result = await shopUseCase!.callValidateCouponCode(couponCode.trim());

    result.fold(
      (error) {
        _appliedCoupon = null;
        _appliedCouponCode = null;
        emit(CouponValidationFailed(
          errorMessage: error,
          itemCount: _cartItems.length,
        ));
      },
      (couponData) {
        _appliedCoupon = couponData;
        _appliedCouponCode = couponCode.trim();
        
        // Debug: Print coupon data when saved
        print('✅ Coupon saved successfully');
        print('✅ Coupon Data: $couponData');
        print('✅ Coupon Code: ${couponCode.trim()}');
        
        // Calculate discount immediately to verify it works
        final subtotal = getSubtotal();
        final discount = getDiscountAmount();
        final total = getTotalAfterDiscount();
        print('✅ After saving coupon - Subtotal: $subtotal, Discount: $discount, Total: $total');
        
        emit(CouponValidated(
          couponData: couponData,
          couponCode: couponCode.trim(),
          itemCount: _cartItems.length,
        ));
        
        // Force a rebuild by emitting CartUpdated after a short delay
        // This ensures the UI updates even if BlocBuilder doesn't catch the state change
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_appliedCoupon != null) {
            emit(CartUpdated(_cartItems.length));
          }
        });
      },
    );
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _appliedCouponCode = null;
    emit(CartUpdated(_cartItems.length));
  }

  // Calculate total price before discount
  double getSubtotal() {
    double total = 0;
    for (var item in _cartItems) {
      total += (item.price ?? 0);
    }
    return total;
  }

  // Calculate discount amount based on coupon
  double getDiscountAmount() {
    if (_appliedCoupon == null) return 0.0;
    
    final subtotal = getSubtotal();
    
    // Debug: Print coupon data to understand structure
    print('🔍 Coupon Data: $_appliedCoupon');
    print('🔍 Coupon Data Keys: ${_appliedCoupon!.keys.toList()}');
    print('🔍 Subtotal: $subtotal');
    
    // Try to get discount type and value from coupon data
    // Check all possible field names
    final discountType = _appliedCoupon!['discount_type']?.toString().toLowerCase() ?? 
                        _appliedCoupon!['type']?.toString().toLowerCase() ?? 
                        _appliedCoupon!['discountType']?.toString().toLowerCase() ??
                        _appliedCoupon!['Type']?.toString().toLowerCase() ??
                        '';
    
    // Try to get discount value from various possible field names
    dynamic discountValue = _appliedCoupon!['discount_percentage'] ?? 
                           _appliedCoupon!['discount_amount'] ?? 
                           _appliedCoupon!['discountPercentage'] ??
                           _appliedCoupon!['discountAmount'] ??
                           _appliedCoupon!['value'] ?? 
                           _appliedCoupon!['Value'] ??
                           _appliedCoupon!['discount'] ?? 
                           _appliedCoupon!['Discount'] ??
                           _appliedCoupon!['amount'] ??
                           _appliedCoupon!['Amount'] ??
                           _appliedCoupon!['percentage'] ??
                           _appliedCoupon!['Percentage'] ??
                           _appliedCoupon!['percent'] ??
                           _appliedCoupon!['Percent'] ??
                           null;
    
    print('🔍 Discount Type: $discountType');
    print('🔍 Discount Value (raw): $discountValue');
    print('🔍 Discount Value Type: ${discountValue?.runtimeType}');
    
    // If discountValue is null, try to find any numeric value in the coupon data
    if (discountValue == null) {
      for (var key in _appliedCoupon!.keys) {
        final value = _appliedCoupon![key];
        if (value is num) {
          discountValue = value;
          print('🔍 Found numeric value in key "$key": $value');
          break;
        } else if (value is String) {
          final parsed = double.tryParse(value);
          if (parsed != null && parsed > 0) {
            discountValue = parsed;
            print('🔍 Found numeric string in key "$key": $value');
            break;
          }
        }
      }
    }
    
    if (discountValue == null) {
      print('⚠️ No discount value found in coupon data');
      return 0.0;
    }
    
    double discountAmount = 0;
    
    // Determine discount type and calculate
    if (discountType == 'percentage' || discountType == 'percent' || discountType == '%' || discountType.contains('percent')) {
      // Percentage discount
      final percentage = double.tryParse(discountValue.toString()) ?? 0;
      discountAmount = subtotal * (percentage / 100);
      print('✅ Calculated Percentage Discount: $discountAmount (${percentage}% of $subtotal)');
    } else if (discountType == 'fixed' || discountType == 'amount' || discountType.contains('fixed') || discountType.contains('amount')) {
      // Fixed amount discount
      discountAmount = double.tryParse(discountValue.toString()) ?? 0;
      print('✅ Calculated Fixed Discount: $discountAmount');
    } else {
      // Default: try to determine if it's percentage or fixed amount
      final value = double.tryParse(discountValue.toString()) ?? 0;
      if (value <= 0) {
        print('⚠️ Invalid discount value: $value');
        return 0.0;
      }
      
      // If value is between 0 and 100, assume it's a percentage
      if (value > 0 && value <= 100) {
        discountAmount = subtotal * (value / 100);
        print('✅ Calculated Default Percentage Discount: $discountAmount (${value}% of $subtotal)');
      } else {
        // Otherwise, assume it's a fixed amount
        discountAmount = value;
        print('✅ Calculated Default Fixed Discount: $discountAmount');
      }
    }
    
    // Ensure discount doesn't exceed subtotal
    final finalDiscount = discountAmount > subtotal ? subtotal : discountAmount;
    print('✅ Final Discount Amount: $finalDiscount');
    print('✅ Subtotal: $subtotal');
    print('✅ Total After Discount: ${subtotal - finalDiscount}');
    return finalDiscount;
  }

  // Calculate total price after discount
  double getTotalAfterDiscount() {
    final subtotal = getSubtotal();
    final discount = getDiscountAmount();
    return subtotal - discount;
  }

  // Get discount percentage or amount text for display
  String getDiscountText() {
    if (_appliedCoupon == null) return '';
    
    final subtotal = getSubtotal();
    if (subtotal == 0) return '';
    
    // Try to get discount type and value from coupon data
    final discountType = _appliedCoupon!['discount_type']?.toString().toLowerCase() ?? 
                        _appliedCoupon!['type']?.toString().toLowerCase() ?? 
                        _appliedCoupon!['discountType']?.toString().toLowerCase() ??
                        _appliedCoupon!['Type']?.toString().toLowerCase() ??
                        '';
    
    // Try to get discount value from various possible field names
    dynamic discountValue = _appliedCoupon!['discount_percentage'] ?? 
                           _appliedCoupon!['discount_amount'] ?? 
                           _appliedCoupon!['discountPercentage'] ??
                           _appliedCoupon!['discountAmount'] ??
                           _appliedCoupon!['value'] ?? 
                           _appliedCoupon!['Value'] ??
                           _appliedCoupon!['discount'] ?? 
                           _appliedCoupon!['Discount'] ??
                           _appliedCoupon!['amount'] ??
                           _appliedCoupon!['Amount'] ??
                           _appliedCoupon!['percentage'] ??
                           _appliedCoupon!['Percentage'] ??
                           _appliedCoupon!['percent'] ??
                           _appliedCoupon!['Percent'] ??
                           null;
    
    // If discountValue is null, try to find any numeric value in the coupon data
    if (discountValue == null) {
      for (var key in _appliedCoupon!.keys) {
        final value = _appliedCoupon![key];
        if (value is num) {
          discountValue = value;
          break;
        } else if (value is String) {
          final parsed = double.tryParse(value);
          if (parsed != null && parsed > 0) {
            discountValue = parsed;
            break;
          }
        }
      }
    }
    
    if (discountValue == null) return '';
    
    // Determine discount type and format text
    if (discountType == 'percentage' || discountType == 'percent' || discountType == '%' || discountType.contains('percent')) {
      // Percentage discount
      final percentage = double.tryParse(discountValue.toString()) ?? 0;
      return 'خصم ${percentage.toStringAsFixed(0)}%';
    } else if (discountType == 'fixed' || discountType == 'amount' || discountType.contains('fixed') || discountType.contains('amount')) {
      // Fixed amount discount - calculate percentage from subtotal
      final fixedAmount = double.tryParse(discountValue.toString()) ?? 0;
      if (fixedAmount > 0 && subtotal > 0) {
        final percentage = (fixedAmount / subtotal) * 100;
        return 'خصم ${percentage.toStringAsFixed(0)}%';
      }
      return 'خصم EGP ${fixedAmount.toStringAsFixed(0)}';
    } else {
      // Default: try to determine if it's percentage or fixed amount
      final value = double.tryParse(discountValue.toString()) ?? 0;
      if (value <= 0) return '';
      
      // If value is between 0 and 100, assume it's a percentage
      if (value > 0 && value <= 100) {
        return 'خصم ${value.toStringAsFixed(0)}%';
      } else {
        // Otherwise, assume it's a fixed amount - calculate percentage
        if (subtotal > 0) {
          final percentage = (value / subtotal) * 100;
          return 'خصم ${percentage.toStringAsFixed(0)}%';
        }
        return 'خصم EGP ${value.toStringAsFixed(0)}';
      }
    }
  }

  /// Process order with the selected payment method
  Future<void> processOrder(String paymentMethod) async {
    if (shopUseCase == null) {
      emit(OrderProcessFailed(
        errorMessage: "خدمة معالجة الطلب غير متاحة",
        itemCount: _cartItems.length,
      ));
      return;
    }

    if (_cartItems.isEmpty) {
      emit(OrderProcessFailed(
        errorMessage: "السلة فارغة. يرجى إضافة منتجات أولاً",
        itemCount: 0,
      ));
      return;
    }

    emit(const OrderProcessing());

    // Get user ID from Hive
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    final memId = employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1";

    // Group items by product ID and count quantities
    final Map<String, int> productQuantities = {};
    for (var item in _cartItems) {
      final productId = item.id ?? '';
      productQuantities[productId] = (productQuantities[productId] ?? 0) + 1;
    }

    // Convert to cart items format for API
    final List<Map<String, dynamic>> cartItemsForApi = [];
    productQuantities.forEach((productId, quantity) {
      cartItemsForApi.add({
        'product_id': productId,
        'qty': quantity,
      });
    });

    // Map payment method to API format
    String paymentMethodForApi = paymentMethod;
    if (paymentMethod == 'cash_on_delivery') {
      paymentMethodForApi = 'cod';
    } else if (paymentMethod == 'vodafone_cash') {
      paymentMethodForApi = 'vodafone_cash';
    } else if (paymentMethod == 'instapay') {
      paymentMethodForApi = 'instapay';
    }

    final result = await shopUseCase!.callProcessOrder(
      memId: memId,
      cartItems: cartItemsForApi,
      paymentMethod: paymentMethodForApi,
      couponCode: _appliedCouponCode,
    );

    result.fold(
      (error) {
        emit(OrderProcessFailed(
          errorMessage: error,
          itemCount: _cartItems.length,
        ));
      },
      (orderData) {
        // Clear cart after successful order
        _cartItems.clear();
        _appliedCoupon = null;
        _appliedCouponCode = null;
        
        emit(OrderProcessed(
          orderId: orderData.orderId ?? '',
          message: orderData.message ?? 'تم إرسال الطلب بنجاح',
        ));
        
        // After showing success, emit CartUpdated to update UI
        Future.delayed(const Duration(milliseconds: 100), () {
          emit(CartUpdated(0));
        });
      },
    );
  }
}

