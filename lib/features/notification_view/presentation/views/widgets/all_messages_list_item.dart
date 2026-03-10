import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/utils/constants.dart';
import '../../../data/models/my_messages_model/datum.dart';

class AllMessagesListItem extends StatelessWidget {
  const AllMessagesListItem({
    super.key,
    required this.messagesList,
    required this.itemIndex,
  });
  final AllMessagesList messagesList;
  final int itemIndex;
  
  @override
  Widget build(BuildContext context) {
    final isUnread = messagesList![itemIndex].seen == "0";
    
    return FadeInLeft(
      delay: Duration(milliseconds: itemIndex * 50),
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          color: isUnread 
              ? const Color(0xFFFEF2F2) // Light red tint for unread
              : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isUnread
                ? kPrimaryColor.withOpacity(0.15)
                : const Color(0xFFE5E7EB).withOpacity(0.5),
            width: isUnread ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 1),
              spreadRadius: 0,
            ),
            if (isUnread)
              BoxShadow(
                color: kPrimaryColor.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: () {},
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 44.w,
                        height: 44.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withOpacity(0.1),
                          border: Border.all(
                            color: kPrimaryColor.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: messagesList![itemIndex].fromEmpImg ?? "",
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: kPrimaryColor.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                color: kPrimaryColor.withOpacity(0.5),
                                size: 20.sp,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: kPrimaryColor.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                color: kPrimaryColor.withOpacity(0.5),
                                size: 20.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Unread indicator dot
                      if (isUnread)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 10.w,
                            height: 10.h,
                            decoration: BoxDecoration(
                              color: kPrimaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 12.w),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Date Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                messagesList![itemIndex].subject.toString(),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                                  color: const Color(0xFF1F2937),
                                  height: 1.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  messagesList![itemIndex].msgDate ?? "",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  messagesList![itemIndex].msgTime ?? "",
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        // Message preview
                        Text(
                          messagesList![itemIndex].message.toString(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6B7280),
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
