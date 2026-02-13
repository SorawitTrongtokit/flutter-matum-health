class Resident {
  final String id;
  final String nationalId;
  final String prefix;
  final String firstName;
  final String lastName;
  final String birthDate;
  final String gender; // 'male' | 'female'
  final String houseId;
  final String relationship;
  final String? disease;

  const Resident({
    required this.id,
    required this.nationalId,
    required this.prefix,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.gender,
    required this.houseId,
    required this.relationship,
    this.disease,
  });

  String get fullName => '$prefix$firstName $lastName';

  factory Resident.fromJson(Map<String, dynamic> json) {
    return Resident(
      id: json['id'] as String,
      nationalId: json['national_id'] as String,
      prefix: json['prefix'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      birthDate: json['birth_date'] as String,
      gender: json['gender'] as String,
      houseId: json['house_id'] as String,
      relationship: json['relationship'] as String,
      disease: json['disease'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'national_id': nationalId,
      'prefix': prefix,
      'first_name': firstName,
      'last_name': lastName,
      'birth_date': birthDate,
      'gender': gender,
      'house_id': houseId,
      'relationship': relationship,
      'disease': disease,
    };
  }
}

class ResidentWithAge extends Resident {
  final int age;
  final String ageGroup;
  final bool hasRecord;

  const ResidentWithAge({
    required super.id,
    required super.nationalId,
    required super.prefix,
    required super.firstName,
    required super.lastName,
    required super.birthDate,
    required super.gender,
    required super.houseId,
    required super.relationship,
    super.disease,
    required this.age,
    required this.ageGroup,
    required this.hasRecord,
  });

  factory ResidentWithAge.fromResident(
    Resident r, {
    required int age,
    required String ageGroup,
    required bool hasRecord,
  }) {
    return ResidentWithAge(
      id: r.id,
      nationalId: r.nationalId,
      prefix: r.prefix,
      firstName: r.firstName,
      lastName: r.lastName,
      birthDate: r.birthDate,
      gender: r.gender,
      houseId: r.houseId,
      relationship: r.relationship,
      disease: r.disease,
      age: age,
      ageGroup: ageGroup,
      hasRecord: hasRecord,
    );
  }
}
