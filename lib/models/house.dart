class House {
  final String id;
  final String houseNumber;
  final int villageNo;
  final String volunteerId;
  final double? latitude;
  final double? longitude;
  final String? photoUrl;

  const House({
    required this.id,
    required this.houseNumber,
    required this.villageNo,
    required this.volunteerId,
    this.latitude,
    this.longitude,
    this.photoUrl,
  });

  factory House.fromJson(Map<String, dynamic> json) {
    return House(
      id: json['id'] as String,
      houseNumber: json['house_number'] as String,
      villageNo: json['village_no'] as int,
      volunteerId: json['volunteer_id'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'house_number': houseNumber,
      'village_no': villageNo,
      'volunteer_id': volunteerId,
      'latitude': latitude,
      'longitude': longitude,
      'photo_url': photoUrl,
    };
  }

  House copyWith({
    String? id,
    String? houseNumber,
    int? villageNo,
    String? volunteerId,
    double? latitude,
    double? longitude,
    String? photoUrl,
  }) {
    return House(
      id: id ?? this.id,
      houseNumber: houseNumber ?? this.houseNumber,
      villageNo: villageNo ?? this.villageNo,
      volunteerId: volunteerId ?? this.volunteerId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class HouseWithStats extends House {
  final int totalResidents;
  final int surveyedCount;
  final int passedCount;
  final int failedCount;

  const HouseWithStats({
    required super.id,
    required super.houseNumber,
    required super.villageNo,
    required super.volunteerId,
    super.latitude,
    super.longitude,
    super.photoUrl,
    required this.totalResidents,
    required this.surveyedCount,
    required this.passedCount,
    required this.failedCount,
  });

  factory HouseWithStats.fromHouse(
    House house, {
    required int totalResidents,
    required int surveyedCount,
    required int passedCount,
    required int failedCount,
  }) {
    return HouseWithStats(
      id: house.id,
      houseNumber: house.houseNumber,
      villageNo: house.villageNo,
      volunteerId: house.volunteerId,
      latitude: house.latitude,
      longitude: house.longitude,
      photoUrl: house.photoUrl,
      totalResidents: totalResidents,
      surveyedCount: surveyedCount,
      passedCount: passedCount,
      failedCount: failedCount,
    );
  }
}
