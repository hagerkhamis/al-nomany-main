part of 'cart_cubit.dart';

@immutable
abstract class CartState {
  const CartState();
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartUpdated extends CartState {
  final int itemCount;

  const CartUpdated(this.itemCount);
}

class CouponValidating extends CartState {
  const CouponValidating();
}

class CouponValidated extends CartState {
  final Map<String, dynamic> couponData;
  final String couponCode;
  final int itemCount;

  const CouponValidated({
    required this.couponData,
    required this.couponCode,
    required this.itemCount,
  });
}

class CouponValidationFailed extends CartState {
  final String errorMessage;
  final int itemCount;

  const CouponValidationFailed({
    required this.errorMessage,
    required this.itemCount,
  });
}

class OrderProcessing extends CartState {
  const OrderProcessing();
}

class OrderProcessed extends CartState {
  final String orderId;
  final String message;

  const OrderProcessed({
    required this.orderId,
    required this.message,
  });
}

class OrderProcessFailed extends CartState {
  final String errorMessage;
  final int itemCount;

  const OrderProcessFailed({
    required this.errorMessage,
    required this.itemCount,
  });
}

