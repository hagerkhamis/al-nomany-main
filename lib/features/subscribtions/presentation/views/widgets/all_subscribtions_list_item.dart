import 'package:flutter/material.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/core/utils/hex_color.dart';
import '../../../data/models/my_messages_model/subscribtions.dart';

class AllSubscriptionsListItem extends StatelessWidget {
  const AllSubscriptionsListItem({
    super.key,
    required this.subscription,
    this.index = 0,
  });
  
  final Subscribtions subscription;
  final int index;
  
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: index.isOdd ? HexColor("FBDDDD") : HexColor("FFF5F5"),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2), // changes position of shadow
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Subscription type header
          Container(
            alignment: Alignment.center,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
              color: _getHeaderColor(subscription.type ?? 'basic'),
            ),
            child: Text(
              _getSubscriptionTypeName(subscription.type ?? 'basic'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          
          // Subscription details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Duration
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "${subscription.numDays?.toString() ?? '0'} يوم",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  
                  Gaps.vGap4,
                  
                  // Title
                  Expanded(
                    child: Center(
                      child: Text(
                        subscription.title ?? 'اشتراك',
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  
                  Gaps.vGap4,
                  
                  // Price
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            subscription.price?.toString() ?? '0',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: HexColor("653CC2"),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Text(
                            "جـنـيـه",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to get header color based on subscription type
  Color _getHeaderColor(String type) {
    switch (type.toLowerCase()) {
      case 'private':
        return HexColor("4CAF50"); // Green for private
      case 'locker':
        return HexColor("2196F3"); // Blue for locker
      case 'basic':
      default:
        return HexColor("AC96DE"); // Purple for basic
    }
  }
  
  // Helper method to get display name for subscription type
  String _getSubscriptionTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'private':
        return 'برايفت';
      case 'locker':
        return 'لوكر';
      case 'basic':
      default:
        return 'أساسي';
    }
  }
}
