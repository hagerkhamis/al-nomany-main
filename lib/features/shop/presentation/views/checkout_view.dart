import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../manager/cubit/cart_cubit.dart';
import '../widgets/checkout_body.dart';

class CheckoutView extends StatelessWidget {
  final CartCubit? cartCubit;

  const CheckoutView({
    super.key,
    this.cartCubit,
  });

  @override
  Widget build(BuildContext context) {
    // Try to get CartCubit from context or use provided one
    CartCubit? existingCartCubit = cartCubit;
    
    if (existingCartCubit == null) {
      try {
        existingCartCubit = context.read<CartCubit>();
      } catch (e) {
        existingCartCubit = null;
      }
    }

    Widget body = const CheckoutBody();
    
    if (existingCartCubit != null) {
      body = BlocProvider.value(
        value: existingCartCubit,
        child: const CheckoutBody(),
      );
    }

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'إتمام الطلب',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
      ),
      body: body,
    );
  }
}

