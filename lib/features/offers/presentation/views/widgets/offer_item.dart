import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/helper.dart';
import 'package:gyms/features/offers/presentation/views/widgets/custom_offer_rateing.dart';

class OfferItem extends StatelessWidget {
  const OfferItem(
      {super.key,
      required this.title,
      required this.rate,
      required this.image,
      required this.price,
      required this.checkFav});
  final String title;
  final String price;
  final String rate;
  final String checkFav;

  final String image;
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  errorWidget: (context, url, error) => Container(
                    width: 80.w,
                    height: 80.h,
                    color: Colors.grey[100],
                    child: Icon(
                      Icons.person,
                      color: kPrimaryColor,
                      size: 30.sp,
                    ),
                  ),
                  progressIndicatorBuilder: (context, url, progress) => Container(
                    width: 80.w,
                    height: 80.h,
                    color: Colors.grey[50],
                    child: Center(
                      child: CircularProgressIndicator(
                          value: progress.progress, color: kPrimaryColor, strokeWidth: 2),
                    ),
                  ),
                  imageUrl: image,
                  height: 80.h,
                  width: 80.w,
                  fit: BoxFit.cover,
                )),
            const SizedBox(width: 12),
            Expanded(
              child: CustomOfferRating(
                title: title,
                price: price,
                rate: rate,
                checkFav: checkFav,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
