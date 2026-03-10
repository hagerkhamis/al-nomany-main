import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/base_one_response.dart';
import 'package:gyms/features/subscribtions/data/models/my_messages_model/subscribtions.dart';

class SubscribtionsModel extends BaseOneResponse {
  final Map<String, dynamic>? meta;
  final Map<String, dynamic>? responseData;
  final String? subscriptionType;

  const SubscribtionsModel({
    super.status,
    super.data,
    super.message,
    this.meta,
    this.responseData,
    this.subscriptionType = 'basic',
  });

  factory SubscribtionsModel.fromJson(Map<String, dynamic> json, {String type = 'basic'}) {
    debugPrint("SubscribtionsModel.fromJson: type=$type, jsonKeys=${json.keys.toList()}");
    
    // Handle the case where the project's standard response wrapper is passed here
    if (json.containsKey('code') && json.containsKey('data') && json['data'] is Map) {
      return SubscribtionsModel.fromJson(json['data'] as Map<String, dynamic>, type: type);
    }

    // Now we expect an object that might have 'status', 'message', and 'data'
    int? statusValue;
    if (json.containsKey('status')) {
      statusValue = int.tryParse(json['status'].toString());
    } else if (json.containsKey('code')) {
      statusValue = int.tryParse(json['code'].toString());
    }
    
    String? msgValue = json['message']?.toString();
    dynamic dataContent = json['data'];
    
    // If dataContent contains our target keys, we continue. 
    // If not, and they are at the root level, we use the root as dataContent.
    if (dataContent is Map<String, dynamic> && 
        (dataContent.containsKey('basic') || dataContent.containsKey('private') || dataContent.containsKey('locker'))) {
      // Correct level
    } else if (dataContent == null && (json.containsKey('basic') || json.containsKey('private') || json.containsKey('locker'))) {
      dataContent = json; 
    }

    // Determine final list of subscriptions
    List<Subscribtions> finalData = [];
    if (dataContent is List) {
       finalData = dataContent.map((e) => _cloneWithCorrectType(Subscribtions.fromJson(e as Map<String, dynamic>), type)).toList();
    } else if (dataContent is Map<String, dynamic>) {
       finalData = _parseSubscriptionsFromMap(dataContent, type) ?? [];
    }

    return SubscribtionsModel(
      status: statusValue ?? 200,
      message: msgValue ?? "Success",
      subscriptionType: type,
      responseData: dataContent is Map<String, dynamic> ? dataContent : null,
      meta: (dataContent is Map<String, dynamic> ? dataContent['meta'] : null) as Map<String, dynamic>?,
      data: finalData,
    );
  }

  static Subscribtions _cloneWithCorrectType(Subscribtions sub, String type) {
    return Subscribtions(
      typeId: sub.typeId?.toString(),
      active: sub.active?.toString(),
      approved: sub.approved?.toString(),
      branchIdFk: sub.branchIdFk?.toString(),
      hesasNumsDaysNum: sub.hesasNumsDaysNum?.toString(),
      numDays: sub.numDays?.toString(),
      price: sub.price?.toString(),
      relatedToHesas: sub.relatedToHesas?.toString(),
      specialOffer: sub.specialOffer?.toString(),
      stopped: sub.stopped?.toString(),
      stoppedDaysNum: sub.stoppedDaysNum?.toString(),
      student: sub.student?.toString(),
      title: sub.title?.toString(),
      details: sub.details?.toString(),
      specialToStd: sub.specialToStd?.toString(),
      subsImage: sub.subsImage?.toString(),
      haletEshtrak: sub.haletEshtrak?.toString(),
      image: sub.image,
      imagePath: sub.imagePath,
      appDisplay: sub.appDisplay?.toString(),
      appNotify: sub.appNotify?.toString(),
      endNotify: sub.endNotify?.toString(),
      expireNumDays: sub.expireNumDays?.toString(),
      inbodyCount: sub.inbodyCount?.toString(),
      points: sub.points?.toString(),
      invitationsCount: sub.invitationsCount?.toString(),
      priceBar: sub.priceBar,
      priceTanta: sub.priceTanta,
      spa: sub.spa?.toString(),
      spaDaysNum: sub.spaDaysNum?.toString(),
      target: sub.target?.toString(),
      type: type,
    );
  }

  static List<Subscribtions>? _parseSubscriptionsFromMap(Map<String, dynamic> data, String type) {
    final subscriptions = <Subscribtions>[];
    
    // Normal cases for Tabs API
    if (type == 'private' && data['private'] != null) {
      for (var sub in (data['private'] as List)) {
        subscriptions.add(_cloneWithCorrectType(_parseItem(sub as Map<String, dynamic>), 'private'));
      }
    } else if (type == 'locker' && data['locker'] != null) {
      for (var sub in (data['locker'] as List)) {
        final lockerSub = sub as Map<String, dynamic>;
        var values = <String, dynamic>{};
        if (lockerSub['values'] != null && lockerSub['values'] is List && (lockerSub['values'] as List).isNotEmpty) {
           values = (lockerSub['values'] as List).first as Map<String, dynamic>;
        }
        
        subscriptions.add(Subscribtions(
          typeId: lockerSub['id']?.toString(),
          title: lockerSub['title']?.toString(),
          numDays: lockerSub['num_days_of_locker']?.toString(),
          price: values['value']?.toString(),
          branchIdFk: values['branch_id']?.toString(),
          type: 'locker',
          active: 'yes',
          approved: '1',
          student: '2',
          specialOffer: '2',
          relatedToHesas: '2',
          hesasNumsDaysNum: '0',
          spa: '2',
          spaDaysNum: '0',
          target: '2',
          invitationsCount: '0',
          inbodyCount: '0',
          appDisplay: '2',
          appNotify: '2',
          endNotify: '2',
          points: '0',
          expireNumDays: '1',
          priceBar: '',
          priceTanta: '',
          image: '',
          details: '',
          specialToStd: 'للجميع',
          haletEshtrak: 'moshtarek',
          imagePath: '',
        ));
      }
    } else if (type == 'basic' && data['basic'] != null) {
      for (var sub in (data['basic'] as List)) {
        subscriptions.add(_cloneWithCorrectType(_parseItem(sub as Map<String, dynamic>), 'basic'));
      }
    } else {
       // Deep search
       data.forEach((key, value) {
         if (value is List && key == type) {
            for (var sub in value) {
               subscriptions.add(_cloneWithCorrectType(_parseItem(sub as Map<String, dynamic>), type));
            }
         }
       });
    }
    
    return subscriptions;
  }

  // Safe item parser that ensures all fields are strings if possible
  static Subscribtions _parseItem(Map<String, dynamic> json) {
    return Subscribtions(
      typeId: json["type_id"]?.toString(),
      active: json["active"]?.toString(),
      approved: json["approved"]?.toString(),
      branchIdFk: json["branch_id_fk"]?.toString(),
      hesasNumsDaysNum: json["hesas_nums_days_num"]?.toString(),
      numDays: json["num_days"]?.toString(),
      price: json["price"]?.toString(),
      relatedToHesas: json["related_to_hesas"]?.toString(),
      specialOffer: json["special_offer"]?.toString(),
      stopped: json["stopped"]?.toString(),
      stoppedDaysNum: json["stopped_days_num"]?.toString(),
      student: json["student"]?.toString(),
      title: json["title"]?.toString(),
      details: json["details"]?.toString(),
      specialToStd: json["special_to_std"]?.toString(),
      subsImage: json["subs_image"]?.toString(),
      haletEshtrak: json["halet_eshtrak"]?.toString(),
      image: json["image"],
      imagePath: json["image_path"],
      appDisplay: json["app_display"]?.toString(),
      appNotify: json["app_notify"]?.toString(),
      endNotify: json["end_notify"]?.toString(),
      expireNumDays: json["expire_num_days"]?.toString(),
      inbodyCount: json["inbody_count"]?.toString(),
      points: json["points"]?.toString(),
      invitationsCount: json["invitations_count"]?.toString(),
      priceBar: json["price_bar"],
      priceTanta: json["price_tanta"],
      spa: json["spa"]?.toString(),
      spaDaysNum: json["spa_days_num"]?.toString(),
      target: json["target"]?.toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': data?.map((e) => e.toJson()).toList(),
        'meta': meta,
        'subscriptionType': subscriptionType,
      };
}
