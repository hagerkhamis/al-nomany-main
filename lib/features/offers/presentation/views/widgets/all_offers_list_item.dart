import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/features/offers/domain/entities/offers_entity.dart';
import 'package:gyms/features/offers/presentation/views/widgets/custom_offer_rateing.dart';
import 'package:gyms/core/widgets/custom_image.dart';

class AllOffersListItem extends StatelessWidget {
  const AllOffersListItem({
    super.key,
    required this.offersList,
    required this.itemIndex,
    this.home = false,
  });
  final OffersEntity offersList;
  final int itemIndex;
  final bool home;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(15),
            ),
            child: CachedNetworkImage(
              imageUrl: offersList.imagePath ?? "",
              width: double.infinity,
              fit: BoxFit.fitWidth,
              placeholder: (context, url) => Container(
                height: 200, // Reasonable fallback height while loading
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                ),
                child: const Center(child: BlankImageWidget()),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                ),
                child: const Center(child: BlankImageWidget()),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: CustomOfferRating(
              title: offersList.offerName!,
              price: offersList.offerValue!,
              rate: offersList.rate!.toString(),
              checkFav: offersList.checkFav!,
            ),
          ),
        ],
      ),
    );
  }
}
