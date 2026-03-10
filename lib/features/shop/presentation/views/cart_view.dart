import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/use_cases/shop_use_case.dart';
import '../../data/repositories/shop_repo_impl.dart';
import '../../data/data_sources/remote_data_source/shop_categories_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_products_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_product_detail_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_coupon_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_order_remote_data_source.dart';
import '../manager/cubit/cart_cubit.dart';
import '../widgets/cart_body.dart';

class CartView extends StatelessWidget {
  final CartCubit? cartCubit;

  const CartView({
    super.key,
    this.cartCubit,
  });

  ShopUseCase _createShopUseCase() {
    return ShopUseCase(
      ShopRepositoryImpl(
        ShopCategoriesRemoteDataSourceImpl(),
        ShopProductsRemoteDataSourceImpl(),
        ShopProductDetailRemoteDataSourceImpl(),
        ShopCouponRemoteDataSourceImpl(),
        ShopOrderRemoteDataSourceImpl(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Try to get CartCubit from context, or use provided one, or create new
    CartCubit? existingCartCubit;
    try {
      existingCartCubit = context.read<CartCubit>();
    } catch (e) {
      existingCartCubit = null;
    }

    final shopUseCase = _createShopUseCase();
    final cubitToUse = cartCubit ?? existingCartCubit ?? CartCubit(shopUseCase: shopUseCase);

    return BlocProvider.value(
      value: cubitToUse,
      child: Scaffold(
      appBar: PreferredSize(
        preferredSize: MediaQuery.of(context).size * .07,
        child: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: kPrimaryColor,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          leadingWidth: MediaQuery.of(context).size.width * .22,
          leading: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
              ),
            ),
          ),
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          backgroundColor: Colors.white,
          title: const Text(
            "سلة التسوق",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 15,
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: const CartBody(),
      ),
    );
  }
}
