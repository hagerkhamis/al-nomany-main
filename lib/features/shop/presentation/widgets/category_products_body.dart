import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_category_entity.dart';
import '../manager/cubit/shop_cubit.dart';
import 'product_card.dart';

class CategoryProductsBody extends StatefulWidget {
  final ProductCategoryEntity category;

  const CategoryProductsBody({
    super.key,
    required this.category,
  });

  @override
  State<CategoryProductsBody> createState() => _CategoryProductsBodyState();
}

class _CategoryProductsBodyState extends State<CategoryProductsBody> {
  String _selectedSort = 'default';

  final List<Map<String, String>> _sortOptions = [
    {'value': 'default', 'label': 'الترتيب الافتراضي'},
    {'value': 'price_low', 'label': 'ترتيب حسب السعر: الأقل'},
    {'value': 'price_high', 'label': 'ترتيب حسب السعر: الأعلى'},
    {'value': 'name_az', 'label': 'ترتيب حسب الاسم: أ-ي'},
    {'value': 'name_za', 'label': 'ترتيب حسب الاسم: ي-أ'},
    {'value': 'newest', 'label': 'ترتيب حسب الأحدث'},
  ];

  void _onSortChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedSort = value;
      });
      context.read<ShopCubit>().sortProducts(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCubit, ShopState>(
      builder: (context, state) {
        debugPrint('🔄 CategoryProductsBody - Current state: ${state.runtimeType}');
        
        if (state is ShopLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ShopError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48.sp, color: Colors.red),
                SizedBox(height: 16.h),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16.sp, color: Colors.red),
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<ShopCubit>().loadProductsByCategory(widget.category.id ?? '');
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        } else if (state is ShopProductsSuccess) {
          debugPrint('✅ CategoryProductsBody - Showing ${state.products.length} products');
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
                        const Color(0xFF9B59B6),
                        const Color(0xFF8E44AD),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.category.nameAr ?? '',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'الرئيسية > المتجر > ${widget.category.nameAr ?? ''}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                // Content section
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Results count
                      Text(
                        'عرض ${state.products.length} من كل النتائج',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: kTextColor,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 16.h),
                      // Filters row
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: kBorderColor),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedSort,
                                  isExpanded: true,
                                  icon: Icon(
                                    Icons.keyboard_arrow_down,
                                    color: kTextColorLight,
                                  ),
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 14.sp,
                                  ),
                                  items: _sortOptions.map((option) {
                                    return DropdownMenuItem<String>(
                                      value: option['value'],
                                      child: Text(
                                        option['label']!,
                                        textDirection: TextDirection.rtl,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: _onSortChanged,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: kBorderColor),
                              ),
                              child: TextField(
                                textDirection: TextDirection.rtl,
                                decoration: InputDecoration(
                                  hintText: '... بحث عن المنتجات',
                                  hintStyle: TextStyle(
                                    color: kTextColorLight,
                                    fontSize: 14.sp,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: kTextColorLight,
                                    size: 20.sp,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 12.h,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      // Products Grid
                      state.products.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.w),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.inventory_2_outlined, size: 64.sp, color: Colors.grey),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'لا توجد منتجات متاحة',
                                      style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                                      textDirection: TextDirection.rtl,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 16.h,
                                childAspectRatio: 0.55,
                              ),
                              itemCount: state.products.length,
                              itemBuilder: (context, index) {
                                debugPrint('🎨 Building product card $index: ${state.products[index].nameAr}');
                                return ProductCard(product: state.products[index]);
                              },
                            ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

