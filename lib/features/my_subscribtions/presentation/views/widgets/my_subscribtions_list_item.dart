import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/features/my_subscribtions/presentation/views/widgets/row_item.dart';
import '../screens/stop_subscription_screen.dart';

import '../../../data/models/my_messages_model/my_subscribtions.dart';

class MySubscribtionsListItem extends StatelessWidget {
  const MySubscribtionsListItem({
    super.key,
    required this.ta3amemList,
    required this.itemIndex,
  });
  final AllSubscribtionsList ta3amemList;
  final int itemIndex;
  // تحديد اللون بناءً على حالة الاشتراك
  Color _getSubscriptionColor() {
    if (ta3amemList == null || itemIndex >= ta3amemList!.length) {
      return Colors.green.shade200.withOpacity(.7);
    }
    final subscription = ta3amemList![itemIndex];
    
    // قراءة الحقول الثلاثة الأساسية مع معالجة null
    // ✅ الحقل الأول: remaining_stop_days
    final remainingDaysStr = subscription.remainingStopDays?.toString().trim() ?? "0";
    // ✅ الحقل الثاني: subs_status
    final statusStr = subscription.subsStatus?.toString().trim().toLowerCase() ?? "";
    // ✅ الحقل الثالث: subs_class
    final classStr = subscription.subsClass?.toString().trim().toLowerCase() ?? "";
    
    // تحويل remaining_stop_days إلى رقم
    final remainingDays = int.tryParse(remainingDaysStr) ?? 0;
    
    // Debug: طباعة الحقول الثلاثة الأساسية
    debugPrint('🎨 Subscription ${itemIndex} - الحقول الثلاثة الأساسية:');
    debugPrint('   ✅ remaining_stop_days=$remainingDaysStr ($remainingDays)');
    debugPrint('   ✅ subs_status=$statusStr');
    debugPrint('   ✅ subs_class=$classStr');
    
    // الأولوية الأولى: التحقق من subs_status - إذا كان منتهياً (expired) → أحمر دائماً
    if (statusStr == "expired" || statusStr.contains("expired") || statusStr.contains("منتهي")) {
      debugPrint('   → اللون: أحمر (منتهي - الأولوية الأولى)');
      return Colors.red.shade200.withOpacity(.7);
    }
    
    // الأولوية الثانية: التحقق من subs_class - إذا كان danger → أحمر
    if (classStr.contains("danger") || classStr.contains("red")) {
      debugPrint('   → اللون: أحمر (من subs_class: text-danger)');
      return Colors.red.shade200.withOpacity(.7);
    }
    
    // الأولوية الثالثة: إذا كان الاشتراك متوقفاً (stopped) → برتقالي
    if (statusStr == "stopped" || statusStr.contains("stopped") || statusStr.contains("متوقف")) {
      debugPrint('   → اللون: برتقالي (متوقف)');
      return Colors.orange.shade200.withOpacity(.7);
    }
    
    // الأولوية الرابعة: التحقق من subs_class كبديل للنجاح
    if (classStr.contains("success") || classStr.contains("green")) {
      debugPrint('   → اللون: أخضر (من subs_class)');
      return Colors.green.shade200.withOpacity(.7);
    }
    
    // الأولوية الخامسة: إذا كان الاشتراك نشطاً → أخضر
    if (statusStr == "active" || statusStr.contains("active") || statusStr.contains("جاري") || statusStr.isEmpty) {
      debugPrint('   → اللون: أخضر (جاري)');
      return Colors.green.shade200.withOpacity(.7);
    }
    
    if (classStr.contains("warning") || classStr.contains("orange")) {
      debugPrint('   → اللون: برتقالي (من subs_class)');
      return Colors.orange.shade200.withOpacity(.7);
    }
    
    // افتراضي: أخضر (افتراض أن الاشتراك جاري إذا لم نجد معلومات)
    debugPrint('   → اللون: أخضر (افتراضي)');
    return Colors.green.shade200.withOpacity(.7);
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionColor = _getSubscriptionColor();
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        children: [
          RotatedBox(
            quarterTurns: 1,
            child: Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width / 3.5,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(
                  Radius.circular(10),
                ),
                color: subscriptionColor,
              ),
              child: Text(
                (ta3amemList != null && itemIndex < ta3amemList!.length) 
                    ? (ta3amemList![itemIndex].subsName ?? "")
                    : "",
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          Container(
              width: MediaQuery.of(context).size.width -
                  MediaQuery.of(context).size.width / 6.5,
              height: MediaQuery.of(context).size.width / 3.5,
              padding: const EdgeInsets.all(15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: subscriptionColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Row(children: [
                    IconText(
                        image: "assets/icon/calender_icon.png",
                        text: (ta3amemList != null && itemIndex < ta3amemList!.length)
                            ? ta3amemList![itemIndex].fromDateAr.toString()
                            : ""),
                    const Spacer(),
                    IconText(
                        image: "assets/icon/money_icon.png",
                        text: (ta3amemList != null && itemIndex < ta3amemList!.length)
                            ? "${ta3amemList![itemIndex].price} جـنـيـه"
                            : "0 جـنـيـه"),
                  ]),
                  Gaps.vGap12,
                  Gaps.vGap20,
                  Row(
                    children: [
                      IconText(
                          image: "assets/icon/calender_icon.png",
                          text: (ta3amemList != null && itemIndex < ta3amemList!.length)
                              ? (ta3amemList![itemIndex].toDateAr ?? "")
                              : ""),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          // You might want to wrap this in a check if you have a detail view
                        },
                        child: Text("التفاصيل",
                            style: TextStyle(
                              fontSize: 15,
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                            )),
                      ),
                      const SizedBox(width: 15),
                      InkWell(
                        onTap: () {
                          if (ta3amemList == null || itemIndex >= ta3amemList!.length) {
                            return;
                          }
                          final subscription = ta3amemList![itemIndex];
                          final remainingDays = subscription.remainingStopDays;
                          
                          // Debug: طباعة القيم قبل الانتقال
                          debugPrint('🛑 Stop Subscription Button Clicked:');
                          debugPrint('   subs_id: ${subscription.subsId}');
                          debugPrint('   remaining_stop_days (raw): $remainingDays');
                          debugPrint('   remaining_stop_days (type): ${remainingDays.runtimeType}');
                          debugPrint('   remaining_stop_days (final): ${remainingDays ?? "0"}');
                          
                          // معالجة القيمة: إذا كانت null أو "null" أو فارغة، استخدم "0"
                          String finalRemainingDays = "0";
                          if (remainingDays != null && 
                              remainingDays.toString().trim().isNotEmpty && 
                              remainingDays.toString().trim().toLowerCase() != "null") {
                            finalRemainingDays = remainingDays.toString().trim();
                          }
                          
                          debugPrint('   → Sending to StopSubscriptionScreen: $finalRemainingDays');
                          
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StopSubscriptionScreen(
                                subId: subscription.subsId?.toString() ?? "",
                                subTypeFk: subscription.subscriptionTypeFk?.toString() ?? "",
                                remainingStopDays: finalRemainingDays,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "وقف الاشتراك",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )),
        ],
      ),
    );
  }
}
