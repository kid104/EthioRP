class EmployeeSkillModel {
  final int? id;
  final int employeeId;
  final String employeeName;
  final String? departmentName;
  final String skillType;
  final String skillName;
  final String levelName;
  final int levelProgress;

  const EmployeeSkillModel({
    this.id,
    required this.employeeId,
    required this.employeeName,
    this.departmentName,
    required this.skillType,
    required this.skillName,
    required this.levelName,
    required this.levelProgress,
  });

  factory EmployeeSkillModel.fromJson(Map<String, dynamic> json) {
    return EmployeeSkillModel(
      id: (json['id'] as num?)?.toInt(),
      employeeId: (json['employeeId'] as num?)?.toInt() ?? 0,
      employeeName: (json['employeeName'] as String?) ?? '',
      departmentName: json['departmentName'] as String?,
      skillType: (json['skillType'] as String?) ?? '',
      skillName: (json['skillName'] as String?) ?? '',
      levelName: (json['levelName'] as String?) ?? '',
      levelProgress: (json['levelProgress'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'departmentName': departmentName,
        'skillType': skillType,
        'skillName': skillName,
        'levelName': levelName,
        'levelProgress': levelProgress,
      };
}

class DepartmentModel {
  final int? id;
  final String name;
  final String companyName;
  final int? parentId;
  final String? parentName;
  final int? managerId;
  final String? managerName;
  final String color;
  final int employeeCount;
  final bool active;

  const DepartmentModel({
    this.id,
    required this.name,
    this.companyName = 'EthioRP',
    this.parentId,
    this.parentName,
    this.managerId,
    this.managerName,
    this.color = '#1D4ED8',
    this.employeeCount = 0,
    this.active = true,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: (json['id'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? '',
      companyName: (json['companyName'] as String?) ?? 'EthioRP',
      parentId: (json['parentId'] as num?)?.toInt(),
      parentName: json['parentName'] as String?,
      managerId: (json['managerId'] as num?)?.toInt(),
      managerName: json['managerName'] as String?,
      color: (json['color'] as String?) ?? '#1D4ED8',
      employeeCount: (json['employeeCount'] as num?)?.toInt() ?? 0,
      active: (json['active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'companyName': companyName,
        'parentId': parentId,
        'managerId': managerId,
        'color': color,
        'active': active,
      };
}

class EmployeeModel {
  final int? id;
  final String name;
  final String? jobTitle;
  final String? workEmail;
  final String? workPhone;
  final String? mobilePhone;
  final String companyName;
  final String? workLocation;
  final String? avatarUrl;
  final String avatarColor;
  final int? departmentId;
  final String? departmentName;
  final int? managerId;
  final String? managerName;
  final String? contractStartDate;
  final String? contractEndDate;
  final String? privateEmail;
  final String? privatePhone;
  final String? homeAddress;
  final String? birthday;
  final String? gender;
  final String? identificationNo;
  final String? emergencyContact;
  final String? emergencyPhone;
  final bool active;
  final List<String> tags;
  final List<EmployeeSkillModel> skills;

  const EmployeeModel({
    this.id,
    required this.name,
    this.jobTitle,
    this.workEmail,
    this.workPhone,
    this.mobilePhone,
    this.companyName = 'EthioRP',
    this.workLocation,
    this.avatarUrl,
    this.avatarColor = '#1D4ED8',
    this.departmentId,
    this.departmentName,
    this.managerId,
    this.managerName,
    this.contractStartDate,
    this.contractEndDate,
    this.privateEmail,
    this.privatePhone,
    this.homeAddress,
    this.birthday,
    this.gender,
    this.identificationNo,
    this.emergencyContact,
    this.emergencyPhone,
    this.active = true,
    this.tags = const [],
    this.skills = const [],
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: (json['id'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? '',
      jobTitle: json['jobTitle'] as String?,
      workEmail: json['workEmail'] as String?,
      workPhone: json['workPhone'] as String?,
      mobilePhone: json['mobilePhone'] as String?,
      companyName: (json['companyName'] as String?) ?? 'EthioRP',
      workLocation: json['workLocation'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      avatarColor: (json['avatarColor'] as String?) ?? '#1D4ED8',
      departmentId: (json['departmentId'] as num?)?.toInt(),
      departmentName: json['departmentName'] as String?,
      managerId: (json['managerId'] as num?)?.toInt(),
      managerName: json['managerName'] as String?,
      contractStartDate: json['contractStartDate'] as String?,
      contractEndDate: json['contractEndDate'] as String?,
      privateEmail: json['privateEmail'] as String?,
      privatePhone: json['privatePhone'] as String?,
      homeAddress: json['homeAddress'] as String?,
      birthday: json['birthday'] as String?,
      gender: json['gender'] as String?,
      identificationNo: json['identificationNo'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      emergencyPhone: json['emergencyPhone'] as String?,
      active: (json['active'] as bool?) ?? true,
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      skills: (json['skills'] as List<dynamic>? ?? [])
          .map((e) => EmployeeSkillModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'jobTitle': jobTitle,
        'workEmail': workEmail,
        'workPhone': workPhone,
        'mobilePhone': mobilePhone,
        'companyName': companyName,
        'workLocation': workLocation,
        'avatarUrl': avatarUrl,
        'avatarColor': avatarColor,
        'departmentId': departmentId,
        'managerId': managerId,
        'contractStartDate': contractStartDate,
        'contractEndDate': contractEndDate,
        'privateEmail': privateEmail,
        'privatePhone': privatePhone,
        'homeAddress': homeAddress,
        'birthday': birthday,
        'gender': gender,
        'identificationNo': identificationNo,
        'emergencyContact': emergencyContact,
        'emergencyPhone': emergencyPhone,
        'active': active,
        'tags': tags,
      };
}
