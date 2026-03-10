import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/use_cases/shop_use_case.dart';
import '../../domain/entities/product_category_entity.dart';
import '../../data/repositories/shop_repo_impl.dart';
import '../../data/data_sources/remote_data_source/shop_categories_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_products_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_product_detail_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_coupon_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_order_remote_data_source.dart';
import '../manager/cubit/cart_cubit.dart';
import '../manager/cubit/shop_cubit.dart';
import '../views/cart_view.dart';
import '../widgets/category_products_body.dart';

class CategoryProductsView extends StatelessWidget {
  final ProductCategoryEntity category;
  final CartCubit? cartCubit;

  const CategoryProductsView({
    super.key,
    required this.category,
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
    final shopUseCase = _createShopUseCase();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            return ShopCubit(shopUseCase, autoLoadCategories: false)..loadProductsByCategory(category.id ?? '');
          },
        ),
        if (cartCubit != null)
          BlocProvider.value(value: cartCubit!)
        else
          BlocProvider(create: (context) => CartCubit(shopUseCase: shopUseCase)),
      ],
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
            title: Text(
              category.nameAr ?? 'المنتجات',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 15,
              ),
            ),
            actions: [
              BlocBuilder<CartCubit, CartState>(
                builder: (context, cartState) {
                  final itemCount = cartState is CartUpdated 
                      ? cartState.itemCount 
                      : (context.read<CartCubit>().itemCount);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: GestureDetector(
                      onTap: () {
                        try {
                          final cartCubit = context.read<CartCubit>();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CartView(cartCubit: cartCubit),
                            ),
                          );
                        } catch (e) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CartView(),
                            ),
                          );
                        }
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.shopping_cart,
                            color: Colors.black,
                          ),
                          if (itemCount > 0)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: kPrimaryColor,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '$itemCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        body: CategoryProductsBody(category: category),
      ),
    );
  }
}
