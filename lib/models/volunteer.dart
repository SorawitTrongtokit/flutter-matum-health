class Volunteer {
  final String id;
  final String nationalId;
  final String name;
  final String? phone;
  final String? authUserId;

  const Volunteer({
    required this.id,
    required this.nationalId,
    required this.name,
    this.phone,
    this.authUserId,
  });

  factory Volunteer.fromJson(Map<String, dynamic> json) {
    return Volunteer(
      id: json['id'] as String,
      nationalId: json['national_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      authUserId: json['auth_user_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'national_id': nationalId,
      'name': name,
      'phone': phone,
      'auth_user_id': authUserId,
    };
  }
}
