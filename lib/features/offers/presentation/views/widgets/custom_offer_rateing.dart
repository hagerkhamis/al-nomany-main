import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gyms/core/utils/gaps.dart';

class CustomOfferRating extends StatelessWidget {
  const CustomOfferRating(
      {super.key,
      required this.title,
      required this.rate,
      required this.price,
      required this.checkFav});
  final String title;
  final String price;
  final String rate;
  final String checkFav;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Gaps.vGap10,
              Text("$price جـنـيـه",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SvgPicture.asset(
              checkFav == "in_fav"
                  ? "assets/images/heart_fav.svg"
                  : "assets/images/Heart.svg",
              color: checkFav == "in_fav" ? Colors.red : null,
              width: 24,
              height: 24,
            ),
            Gaps.vGap10,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 18),
                const SizedBox(width: 4),
                Text(rate, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
