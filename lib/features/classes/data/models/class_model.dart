import 'package:equatable/equatable.dart';
import '../../../../core/utils/functions/base_one_response.dart';

class GymClass extends Equatable {
  final String? id;
  final String? type;
  final String? branchId;
  final String? classType;
  final String? date;
  final String? dateAr;
  final String? classTitle;
  final String? publisher;
  final String? day;
  final String? time;
  final String? dayNameEn;
  final String? dayNameAr;

  const GymClass({
    this.id,
    this.type,
    this.branchId,
    this.classType,
    this.date,
    this.dateAr,
    this.classTitle,
    this.publisher,
    this.day,
    this.time,
    this.dayNameEn,
    this.dayNameAr,
  });

  factory GymClass.fromJson(Map<String, dynamic> json) {
    return GymClass(
      id: json['id']?.toString(),
      type: json['type']?.toString(),
      branchId: json['branch_id']?.toString(),
      classType: json['class_type']?.toString(),
      date: json['date']?.toString(),
      dateAr: json['date_ar']?.toString(),
      classTitle: json['class_title']?.toString(),
      publisher: json['publisher']?.toString(),
      day: json['day']?.toString(),
      time: json['time']?.toString(),
      dayNameEn: json['day_name_en']?.toString(),
      dayNameAr: json['day_name_ar']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        branchId,
        classType,
        date,
        dateAr,
        classTitle,
        publisher,
        day,
        time,
        dayNameEn,
        dayNameAr,
      ];
}

class ClassModel extends BaseOneResponse {
  const ClassModel({
    super.status,
    super.message,
    super.data,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      status: json['status'] is int ? json['status'] : int.tryParse(json['status']?.toString() ?? '0'),
      message: json['message']?.toString(),
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => GymClass.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
