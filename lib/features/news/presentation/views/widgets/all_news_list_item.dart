import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/features/news/domain/entities/news.dart';

class AllNewsListItem extends StatelessWidget {
  const AllNewsListItem({
    super.key,
    required this.newsList,
    required this.itemIndex,
  });
  final NewsEntity newsList;
  final int itemIndex;
  
  // Helper method to check if image URL is valid
  bool _isValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
  
  @override
  Widget build(BuildContext context) {
    final hasValidImage = _isValidImageUrl(newsList.mainImage);
    
    return FadeInUp(
      delay: Duration(milliseconds: itemIndex * 100),
      duration: const Duration(milliseconds: 400),
      child: Container(
        margin: EdgeInsets.only(bottom: hasValidImage ? 20.h : 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: const Color(0xFFE5E7EB).withOpacity(0.4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.015),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section - Only show if image exists
            if (hasValidImage)
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18.r),
                  topRight: Radius.circular(18.r),
                ),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: newsList.mainImage!,
                      height: 200.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 200.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFFF3F4F6),
                              const Color(0xFFE5E7EB),
                            ],
                          ),
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 24.w,
                            height: 24.h,
                            child: CircularProgressIndicator(
                              color: kPrimaryColor.withOpacity(0.6),
                              strokeWidth: 2.5,
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => const SizedBox.shrink(),
                    ),
                    // Gradient overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 70.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // "خبر جديد" Badge
                    Positioned(
                      top: 14.h,
                      left: 14.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(14.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          "خبر جديد",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Content Section
            Padding(
              padding: EdgeInsets.all(hasValidImage ? 16.w : 14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "خبر جديد" Badge - Show at top if no image
                  if (!hasValidImage)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          "خبر جديد",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    newsList.newsTitleAr ?? "",
                    style: TextStyle(
                      fontSize: hasValidImage ? 15.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                      height: 1.5,
                      letterSpacing: 0.1,
                    ),
                    textAlign: TextAlign.start,
                    maxLines: hasValidImage ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: hasValidImage ? 12.h : 10.h),
                  // Read more indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "اقرأ المزيد",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: kPrimaryColor.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(
                        Icons.arrow_back_ios_new,
                        size: 11.sp,
                        color: kPrimaryColor.withOpacity(0.9),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
}
