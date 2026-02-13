class AgeGroupStats {
  final String ageGroup;
  final int total;
  final int passed;
  final int failed;
  final int passedPercent;

  const AgeGroupStats({
    required this.ageGroup,
    required this.total,
    required this.passed,
    required this.failed,
    required this.passedPercent,
  });
}

class VillageStats {
  final int villageNo;
  final int totalHouses;
  final int surveyedHouses;
  final int passedHouses;
  final int failedHouses;
  final int passedPercent;

  const VillageStats({
    required this.villageNo,
    required this.totalHouses,
    required this.surveyedHouses,
    required this.passedHouses,
    required this.failedHouses,
    required this.passedPercent,
  });
}

class DashboardStats {
  final int totalResidents;
  final int surveyedCount;
  final int coveragePercent;
  final List<AgeGroupStats> byAgeGroup;
  final List<VillageStats> byVillage;

  const DashboardStats({
    required this.totalResidents,
    required this.surveyedCount,
    required this.coveragePercent,
    required this.byAgeGroup,
    required this.byVillage,
  });
}

class HouseMapData {
  final String id;
  final String houseNumber;
  final int villageNo;
  final double latitude;
  final double longitude;
  final int totalResidents;
  final int surveyedCount;
  final String status; // 'complete' | 'partial' | 'not_surveyed'
  final String headOfHouse;
  final List<ResidentMapInfo> residents;

  const HouseMapData({
    required this.id,
    required this.houseNumber,
    required this.villageNo,
    required this.latitude,
    required this.longitude,
    required this.totalResidents,
    required this.surveyedCount,
    required this.status,
    required this.headOfHouse,
    required this.residents,
  });
}

class ResidentMapInfo {
  final String id;
  final String name;
  final String relationship;
  final String status; // 'passed' | 'failed' | 'other' | 'not_surveyed'
  final String? dependency;

  const ResidentMapInfo({
    required this.id,
    required this.name,
    required this.relationship,
    required this.status,
    this.dependency,
  });
}
