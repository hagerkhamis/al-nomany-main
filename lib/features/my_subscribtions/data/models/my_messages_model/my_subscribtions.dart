import 'package:flutter/foundation.dart';
import '../../../domain/entities/my_subscribtions_entity.dart';

typedef AllSubscribtionsList = List<MySubscribtionsEntity>?;

class MySubscribtions extends MySubscribtionsEntity {
  const MySubscribtions({
    super.subsId,
    super.captainName,
    super.fromDateAr,
    super.haveEgraaStop,
    super.memIdFk,
    super.stopFromAr,
    super.stopToAr,
    super.price,
    super.subsName,
    super.subscriptionTypeFk,
    super.toDateAr,
    super.details,
    super.remainingStopDays,
    super.subsStatus,
    super.subsClass,
  });

  factory MySubscribtions.fromJson(Map<String, dynamic> json) {
    // معالجة remaining_stop_days بشكل صحيح
    dynamic remainingDaysValue = json["remaining_stop_days"];
    String? remainingDaysStr;
    
    if (remainingDaysValue != null) {
      if (remainingDaysValue is int) {
        remainingDaysStr = remainingDaysValue.toString();
      } else if (remainingDaysValue is String) {
        remainingDaysStr = remainingDaysValue.trim();
      } else {
        remainingDaysStr = remainingDaysValue.toString().trim();
      }
      
      // إذا كانت القيمة "null" كـ string، اجعلها null
      if (remainingDaysStr.toLowerCase() == "null" || remainingDaysStr.isEmpty) {
        remainingDaysStr = null;
      }
    }
    
    // حساب remaining_stop_days بناءً على البيانات الفعلية
    remainingDaysStr = _calculateRemainingStopDays(
      json,
      remainingDaysStr,
    );
    
    // الحصول على الحقول الثلاثة الأساسية
    final subsStatus = json["subs_status"]?.toString();
    final subsClass = json["subs_class"]?.toString();
    
    // Debug: طباعة القيم المستلمة (الحقول الثلاثة الأساسية)
    debugPrint('📦 MySubscribtions.fromJson:');
    debugPrint('   subs_id: ${json["subs_id"]}');
    debugPrint('   ✅ remaining_stop_days (raw): $remainingDaysValue');
    debugPrint('   ✅ remaining_stop_days (final): $remainingDaysStr');
    debugPrint('   ✅ subs_status: $subsStatus');
    debugPrint('   ✅ subs_class: $subsClass');
    debugPrint('   stopped_days_num (raw): ${json["stopped_days_num"]}');
    debugPrint('   stop_from_ar: ${json["stop_from_ar"]}');
    debugPrint('   stop_to_ar: ${json["stop_to_ar"]}');
    
    return MySubscribtions(
      subsId: json["subs_id"],
      captainName: json["captain_name"],
      fromDateAr: json["from_date_ar"],
      haveEgraaStop: json["have_egraa_stop"],
      memIdFk: json["mem_id_fk"],
      stopFromAr: json["stop_from_ar"],
      stopToAr: json["stop_to_ar"],
      price: json["price"],
      subsName: json["subs_name"],
      subscriptionTypeFk: json["subscription_type_fk"],
      toDateAr: json["to_date_ar"],
      details: json["details"],
      // الحقول الثلاثة الأساسية المستخدمة في تحديد اللون والحالة
      remainingStopDays: remainingDaysStr,  // ✅ الحقل الأول
      subsStatus: subsStatus,                // ✅ الحقل الثاني
      subsClass: subsClass,                  // ✅ الحقل الثالث
    );
  }

  /// حساب الأيام المتبقية للوقف بناءً على البيانات الفعلية
  /// 
  /// المنطق:
  /// - الباك إند يحسب remaining_stop_days ويُرسلها في الـ API
  /// - نستخدم القيمة القادمة من السيرفر مباشرة بدون إعادة حساب
  /// - فقط نتحقق من أن القيمة صحيحة (رقم صحيح أو "0")
  static String? _calculateRemainingStopDays(
    Map<String, dynamic> json,
    String? currentRemainingDays,
  ) {
    try {
      // الحصول على حالة الاشتراك أولاً
      final subsStatus = json["subs_status"]?.toString().trim().toLowerCase() ?? "";
      
      // إذا كان الاشتراك منتهياً (expired)، ارجع 0 مباشرة
      // لأن الاشتراك المنتهي لا يمكن أن يكون له أيام وقف متبقية
      if (subsStatus == "expired" || subsStatus.contains("expired") || subsStatus.contains("منتهي")) {
        debugPrint('   ⚠️ Subscription is expired, returning 0 for remaining_stop_days');
        return "0";
      }
      
      // استخدام القيمة القادمة من السيرفر مباشرة (حتى لو كانت "0")
      // الباك إند هو المسؤول عن حساب remaining_stop_days
      if (currentRemainingDays != null && currentRemainingDays.isNotEmpty) {
        // التحقق من أن القيمة صحيحة (رقم صحيح أو "0")
        final trimmedValue = currentRemainingDays.trim();
        if (trimmedValue.toLowerCase() != "null" && trimmedValue.isNotEmpty) {
          final currentDays = int.tryParse(trimmedValue);
          if (currentDays != null && currentDays >= 0) {
            debugPrint('   ✅ Using remaining_stop_days from server: $currentDays');
            return trimmedValue;
          }
        }
      }

      // Fallback: إذا لم تكن هناك قيمة من السيرفر، ارجع 0
      // الباك إند هو المسؤول عن حساب remaining_stop_days
      debugPrint('   ⚠️ No valid remaining_stop_days from server, returning 0');
      return "0";
    } catch (e) {
      debugPrint('   ❌ Error calculating remaining_stop_days: $e');
      return currentRemainingDays ?? "0";
    }
  }

  /// تحويل تاريخ من String إلى DateTime
  static DateTime? _parseDate(String dateStr) {
    try {
      if (dateStr.isEmpty) return null;
      
      // تنسيق التاريخ المتوقع: "yyyy-MM-dd"
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final year = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final day = int.tryParse(parts[2]);
        
        if (year != null && month != null && day != null) {
          return DateTime(year, month, day);
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('   ❌ Error parsing date "$dateStr": $e');
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
        "subs_id": subsId,
        "captain_name": captainName,
        "from_date_ar": fromDateAr,
        "have_egraa_stop": haveEgraaStop,
        "mem_id_fk": memIdFk,
        "stop_from_ar": stopFromAr,
        "stop_to_ar": stopToAr,
        "price": price,
        "subs_name": subsName,
        "subscription_type_fk": subscriptionTypeFk,
        "to_date_ar": toDateAr,
        "details": details,
        "remaining_stop_days": remainingStopDays,
        "subs_status": subsStatus,
        "subs_class": subsClass
      };
}
