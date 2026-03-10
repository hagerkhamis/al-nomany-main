import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product_category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/cubit/cart_cubit.dart';
import '../manager/cubit/shop_cubit.dart';
import 'product_card.dart';

class ProductDetailBody extends StatefulWidget {
  final ProductEntity initialProduct;

  const ProductDetailBody({
    super.key,
    required this.initialProduct,
  });

  @override
  State<ProductDetailBody> createState() => _ProductDetailBodyState();
}

class _ProductDetailBodyState extends State<ProductDetailBody> {
  int _quantity = 1;
  int _selectedImageIndex = 0;
  final Set<String> _failedImages = {};
  
  ProductEntity get _product {
    // Get product from state if available, otherwise use initial product
    final state = context.read<ShopCubit>().state;
    if (state is ShopProductDetailSuccess) {
      return state.product;
    }
    return widget.initialProduct;
  }
  
  ProductCategoryEntity? get _category {
    final state = context.read<ShopCubit>().state;
    if (state is ShopProductDetailSuccess) {
      return state.category;
    }
    return null;
  }
  
  List<String> get _productImages {
    final state = context.read<ShopCubit>().state;
    List<String> images = [];
    
    if (state is ShopProductDetailSuccess) {
      images = List<String>.from(state.productImages);
    }
    
    // Add main product image if not already in the list
    final mainImage = _product.imageUrl;
    if (mainImage != null && mainImage.trim().isNotEmpty && !mainImage.trim().toLowerCase().contains("null")) {
      final normalizedMainImage = mainImage.trim().toLowerCase();
      final mainImageExists = images.any((img) => 
        img.trim().toLowerCase() == normalizedMainImage
      );
      
      if (!mainImageExists) {
        images = [mainImage, ...images];
      }
    }
    
    // Filter out invalid URLs (empty, null strings, or non-http strings) and failed images
    final filteredImages = images.where((img) {
      final trimmed = img.trim();
      return trimmed.isNotEmpty && 
             !trimmed.toLowerCase().contains("null") && 
             trimmed.startsWith("http") &&
             !_failedImages.contains(trimmed);
    }).toList();

    // Ensure _selectedImageIndex remains valid
    if (_selectedImageIndex >= filteredImages.length && filteredImages.isNotEmpty) {
      _selectedImageIndex = filteredImages.length - 1;
    } else if (filteredImages.isEmpty) {
      _selectedImageIndex = 0;
    }

    return filteredImages;
  }
  
  String get _currentImageUrl {
    final images = _productImages;
    if (images.isNotEmpty && _selectedImageIndex < images.length) {
      return images[_selectedImageIndex];
    }
    // Fallback to main product image
    return _product.imageUrl ?? '';
  }
  
  @override
  void initState() {
    super.initState();
    // Reset selected image index when product changes
    _selectedImageIndex = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final images = _productImages;
      debugPrint('📸 initState - Total images: ${images.length}');
    });
  }
  
  @override
  void didUpdateWidget(ProductDetailBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selected image index when product changes
    if (oldWidget.initialProduct.id != widget.initialProduct.id) {
      _selectedImageIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final images = _productImages;
        debugPrint('📸 didUpdateWidget - Total images: ${images.length}');
      });
    }
  }
  
  List<ProductEntity> get _relatedProducts {
    final state = context.read<ShopCubit>().state;
    if (state is ShopProductDetailSuccess) {
      return state.relatedProducts;
    }
    if (state is ShopProductsSuccess) {
      return state.products;
    }
    return [];
  }

  String _getBadgeText() {
    switch (_product.badge) {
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
    switch (_product.badge) {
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
    return BlocBuilder<ShopCubit, ShopState>(
      builder: (context, state) {
        if (state is ShopLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        
        if (state is ShopError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64.sp,
                  color: Colors.red,
                ),
                SizedBox(height: 16.h),
                Text(
                  state.message,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.red,
                  ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<ShopCubit>().loadProductDetail(widget.initialProduct.id ?? '');
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }
        
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Breadcrumb Navigation
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                color: const Color(0xFF1E3A5F),
                width: double.infinity,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: TextDirection.rtl,
                    children: [
                      _buildBreadcrumbItem('الرئيسية', null),
                      _buildBreadcrumbItem('المتجر', null),
                      if (_category != null)
                        _buildBreadcrumbItem(_category!.nameAr ?? 'مكملات بروتين', null),
                      _buildBreadcrumbItem(
                        _product.nameAr ?? '',
                        Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              // Main Content
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Product Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final images = _productImages;
                            final hasImages = images.isNotEmpty;
                            
                            final spacing = hasImages ? 16.w : 0.0;
                            final totalAvailableWidth = constraints.maxWidth;
                            final imageWidth = (totalAvailableWidth - spacing) / 2;
                            final infoWidth = hasImages ? (totalAvailableWidth - spacing) / 2 : totalAvailableWidth;
                            
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              textDirection: TextDirection.rtl,
                              children: [
                                // Right Column - Product Image (Only if images exist)
                                if (hasImages) ...[
                                  SizedBox(
                                    width: imageWidth,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // Main Product Image
                                        BlocBuilder<ShopCubit, ShopState>(
                                          builder: (context, state) {
                                            final currentImageUrl = _currentImageUrl;
                                            
                                            return Stack(
                                              children: [
                                                Container(
                                                  height: 250.h,
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[100],
                                                    borderRadius: BorderRadius.circular(12.r),
                                                  ),
                                                  child: currentImageUrl.isNotEmpty
                                                      ? ClipRRect(
                                                          borderRadius: BorderRadius.circular(12.r),
                                                          child: CachedNetworkImage(
                                                            imageUrl: currentImageUrl,
                                                            fit: BoxFit.contain,
                                                            placeholder: (context, url) => Container(
                                                              color: Colors.grey[100],
                                                            ),
                                                            errorWidget: (context, url, error) {
                                                              // Add to failed images if not already there
                                                              if (!_failedImages.contains(url)) {
                                                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                                                  setState(() {
                                                                    _failedImages.add(url);
                                                                  });
                                                                });
                                                              }
                                                              return _buildPlaceholder();
                                                            },
                                                          ),
                                                        )
                                                      : _buildPlaceholder(),
                                                ),
                                                // Badge
                                                if (_product.badge != null)
                                                  Positioned(
                                                    top: 8.h,
                                                    left: 8.w,
                                                    child: Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                      decoration: BoxDecoration(
                                                        color: _getBadgeColor(),
                                                        borderRadius: BorderRadius.circular(6.r),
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
                                            );
                                          },
                                        ),
                                        // Thumbnail Images
                                        BlocBuilder<ShopCubit, ShopState>(
                                          buildWhen: (previous, current) {
                                            // Rebuild when product detail state changes
                                            return current is ShopProductDetailSuccess || 
                                                   current is ShopLoading ||
                                                   (previous is ShopProductDetailSuccess && current is ShopProductDetailSuccess);
                                          },
                                          builder: (context, state) {
                                            final thumbImages = _productImages;
                                            
                                            if (thumbImages.isEmpty) {
                                              return const SizedBox.shrink();
                                            }
                                            
                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 12.h),
                                                SizedBox(
                                                  height: 70.h,
                                                  child: ListView.builder(
                                                    scrollDirection: Axis.horizontal,
                                                    itemCount: thumbImages.length,
                                                    physics: const BouncingScrollPhysics(),
                                                    shrinkWrap: true,
                                                    itemBuilder: (context, index) {
                                                      final isSelected = _selectedImageIndex == index;
                                                      final imageUrl = thumbImages[index];
                                                      
                                                      return GestureDetector(
                                                        onTap: () {
                                                          setState(() {
                                                            _selectedImageIndex = index;
                                                          });
                                                        },
                                                        child: Container(
                                                          width: 70.w,
                                                          margin: EdgeInsets.only(left: 8.w),
                                                          decoration: BoxDecoration(
                                                            border: Border.all(
                                                              color: isSelected ? kPrimaryColor : kBorderColor,
                                                              width: isSelected ? 2.5 : 1,
                                                            ),
                                                            borderRadius: BorderRadius.circular(8.r),
                                                            color: Colors.grey[100],
                                                          ),
                                                          child: ClipRRect(
                                                            borderRadius: BorderRadius.circular(7.r),
                                                            child: CachedNetworkImage(
                                                              imageUrl: imageUrl,
                                                              fit: BoxFit.cover,
                                                              width: 70.w,
                                                              height: 70.h,
                                                              placeholder: (context, url) => Container(
                                                                color: Colors.grey[200],
                                                              ),
                                                              errorWidget: (context, url, error) {
                                                                // Add to failed images if not already there
                                                                if (!_failedImages.contains(url)) {
                                                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                                                    setState(() {
                                                                      _failedImages.add(url);
                                                                    });
                                                                  });
                                                                }
                                                                return Container(
                                                                  color: Colors.grey[100],
                                                                  child: Icon(Icons.broken_image_outlined, size: 20.sp, color: Colors.grey[400]),
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: spacing),
                                ],
                                // Left Column - Product Info
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: infoWidth,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    textDirection: TextDirection.rtl,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                        // Product Name
                                        Text(
                                          _product.nameAr ?? '',
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                          textDirection: TextDirection.rtl,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                        if (_product.nameEn != null) ...[
                                          SizedBox(height: 4.h),
                                          Text(
                                            _product.nameEn!,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              color: kTextColorLight,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ],
                                        SizedBox(height: 12.h),
                                        // Price
                                        Row(
                                          textDirection: TextDirection.rtl,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (_product.oldPrice != null && _product.oldPrice! > 0) ...[
                                              Flexible(
                                                child: Text(
                                                  'EGP ${_product.oldPrice!.toStringAsFixed(0)}',
                                                  style: TextStyle(
                                                    fontSize: 14.sp,
                                                    color: kTextColorLight,
                                                    decoration: TextDecoration.lineThrough,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                            ],
                                            Flexible(
                                              child: Text(
                                                'EGP ${_product.price?.toStringAsFixed(0) ?? '0'}',
                                                style: TextStyle(
                                                  fontSize: 22.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: kPrimaryColor,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        // Availability Badge
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                          decoration: BoxDecoration(
                                            color: (_product.isAvailable ?? true)
                                                ? Colors.green[50]
                                                : Colors.red[50],
                                            borderRadius: BorderRadius.circular(6.r),
                                            border: Border.all(
                                              color: (_product.isAvailable ?? true)
                                                  ? Colors.green[200]!
                                                  : Colors.red[200]!,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            textDirection: TextDirection.rtl,
                                            children: [
                                              Icon(
                                                (_product.isAvailable ?? true)
                                                    ? Icons.check_circle
                                                    : Icons.cancel,
                                                color: (_product.isAvailable ?? true)
                                                    ? Colors.green
                                                    : Colors.red,
                                                size: 14.sp,
                                              ),
                                              SizedBox(width: 4.w),
                                              Text(
                                                (_product.isAvailable ?? true) ? 'متوفر' : 'غير متوفر',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: (_product.isAvailable ?? true)
                                                      ? Colors.green[700]
                                                      : Colors.red[700],
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textDirection: TextDirection.rtl,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 16.h),
                                        // Quantity Selector and Add to Cart Row
                                        Row(
                                          textDirection: TextDirection.rtl,
                                          children: [
                                            // Quantity Selector
                                            Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(color: kBorderColor),
                                                borderRadius: BorderRadius.circular(8.r),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    onPressed: _quantity > 1
                                                        ? () {
                                                            setState(() {
                                                              _quantity--;
                                                            });
                                                          }
                                                        : null,
                                                    icon: const Icon(Icons.remove),
                                                    iconSize: 18.sp,
                                                    padding: EdgeInsets.all(4.w),
                                                    constraints: BoxConstraints(
                                                      minWidth: 32.w,
                                                      minHeight: 32.h,
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                                    child: Text(
                                                      '$_quantity',
                                                      style: TextStyle(
                                                        fontSize: 16.sp,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    onPressed: _quantity < (_product.quantity ?? 0)
                                                        ? () {
                                                            setState(() {
                                                              _quantity++;
                                                            });
                                                          }
                                                        : null,
                                                    icon: const Icon(Icons.add),
                                                    iconSize: 18.sp,
                                                    padding: EdgeInsets.all(4.w),
                                                    constraints: BoxConstraints(
                                                      minWidth: 32.w,
                                                      minHeight: 32.h,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 12.w),
                                            // Add to Cart Button
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                onPressed: (_product.isAvailable ?? true)
                                                    ? () {
                                                        for (int i = 0; i < _quantity; i++) {
                                                          context.read<CartCubit>().addToCart(_product);
                                                        }
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              'تم إضافة ${_product.nameAr ?? 'المنتج'} إلى السلة',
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
                                                  padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8.r),
                                                  ),
                                                ),
                                                icon: const Icon(Icons.shopping_cart, size: 18),
                                                label: Text(
                                                  'إضافة إلى السلة',
                                                  style: TextStyle(
                                                    fontSize: 14.sp,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textDirection: TextDirection.rtl,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        // Category Link
                                        if (_category != null)
                                          GestureDetector(
                                            onTap: () {
                                              // Navigate to category products
                                            },
                                            child: Text(
                                              'التصنيف: ${_category!.nameAr ?? 'مكملات بروتين'}',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: kPrimaryColor,
                                                decoration: TextDecoration.underline,
                                              ),
                                              textDirection: TextDirection.rtl,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    // Description Section
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: kBorderColor),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: kPrimaryColor,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(8.r),
                                topLeft: Radius.circular(8.r),
                              ),
                            ),
                            alignment: Alignment.centerRight,
                            child: Text(
                              'الوصف',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              textDirection: TextDirection.rtl,
                              children: [
                                Text(
                                  '${_product.nameAr ?? ''} ${_product.nameEn ?? ''}',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  _product.description ?? 
                                  'لا يوجد وصف متاح لهذا المنتج حالياً.',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.black87,
                                    height: 1.5,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    // Related Products Section
                    BlocBuilder<ShopCubit, ShopState>(
                      builder: (context, state) {
                        final relatedProducts = _relatedProducts;
                        if (relatedProducts.isNotEmpty) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'منتجات ذات صلة',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                              SizedBox(height: 16.h),
                              SizedBox(
                                height: 280.h,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: relatedProducts.length > 4 ? 4 : relatedProducts.length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 160.w,
                                      margin: EdgeInsets.only(left: 12.w),
                                      child: ProductCard(product: relatedProducts[index]),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreadcrumbItem(String text, Color? color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              color: color ?? Colors.white70,
            ),
            textDirection: TextDirection.rtl,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (color == null) ...[
          SizedBox(width: 6.w),
          Text(
            '-',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white70,
            ),
          ),
          SizedBox(width: 6.w),
        ],
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 250.h,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: Icon(
          Icons.image,
          size: 64.sp,
          color: Colors.grey[300],
        ),
      ),
    );
  }
}

