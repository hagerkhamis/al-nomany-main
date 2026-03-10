import 'package:flutter/foundation.dart';
import '../../../../domain/entities/employee_entity.dart';

class Employee extends EmployeeEntity {
  const Employee({
    super.image,
    super.active,
    super.blocked,
    super.branchIdFk,
    super.branchName,
    super.gender,
    super.imgPath,
    super.mCode,
    super.memId,
    super.phone,
    super.name,
    super.barcodePath,
    super.birthDate,
    super.isBirthday,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    debugPrint('🔵 Employee.fromJson - Parsing employee data');
    debugPrint('🔵 Employee.fromJson - json keys: ${json.keys.toList()}');
    debugPrint('🔵 Employee.fromJson - mem_id: ${json['mem_id']} (type: ${json['mem_id'].runtimeType})');
    debugPrint('🔵 Employee.fromJson - m_code: ${json['m_code']} (type: ${json['m_code'].runtimeType})');
    debugPrint('🔵 Employee.fromJson - phone: ${json['phone']} (type: ${json['phone'].runtimeType})');
    debugPrint('🔵 Employee.fromJson - name: ${json['name']} (type: ${json['name'].runtimeType})');
    
    final employee = Employee(
      image: json['emp_img'] ?? json['image'],
      active: json['active'],
      blocked: json['blocked'],
      branchIdFk: json['branch_id_fk'],
      branchName: json['branch_name'],
      gender: json['gender'],
      imgPath: json['img_path'],
      mCode: json['m_code']?.toString(),
      memId: json['mem_id']?.toString(),
      phone: json['phone']?.toString(),
      name: json['name']?.toString(),
      barcodePath: json['barcode_path']?.toString(),
      birthDate: json['birth_date']?.toString(),
      isBirthday: json['is_birthday']?.toString(),
    );
    
    debugPrint('🔵 Employee.fromJson - Created employee with memId: ${employee.memId}, mCode: ${employee.mCode}, phone: ${employee.phone}');
    return employee;
  }

  Map<String, dynamic> toJson() => {
        'emp_img': image,
        'active': active,
        'blocked': blocked,
        'branch_id_fk': branchIdFk,
        'branch_name': branchName,
        'gender': gender,
        'img_path': imgPath,
        'm_code': mCode,
        'mem_id': memId,
        'phone': phone,
        'name': name,
        'barcode_path': barcodePath,
        'birth_date': birthDate,
        'is_birthday': isBirthday
      };
}
