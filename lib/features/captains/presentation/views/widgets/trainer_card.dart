import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gyms/core/widgets/custom_image.dart';
import 'package:gyms/features/captains/presentation/views/widgets/trainer_info.dart';
import 'package:gyms/features/captains/domain/entities/captains_entity.dart';

class TrainerCard extends StatelessWidget {
  const TrainerCard({
    super.key,
    required this.captainsEntity,
  });

  final CaptainsEntity captainsEntity;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image - flexible to fit grid cell and prevent overflow
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: CachedNetworkImage(
                imageUrl: captainsEntity.imagePath ?? "",
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => const BlankImageWidget(),
                errorWidget: (context, url, error) => const BlankImageWidget(),
                imageBuilder: (context, imageProvider) => Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
          ),
          // Name and icon - below image, no overlap
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.grey[100],
                  child: SvgPicture.asset(
                    "assets/images/Group.svg",
                    height: 18,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TrainerInfo(
                    name: captainsEntity.name ?? "",
                    role: 'مدرب أول',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
