import 'package:flutter_test/flutter_test.dart';
import 'package:healthy_family_app/models/volunteer.dart';
import 'package:healthy_family_app/models/house.dart';
import 'package:healthy_family_app/models/resident.dart';
import 'package:healthy_family_app/models/health_record.dart';
import 'package:healthy_family_app/models/dashboard_stats.dart';

void main() {
  group('Volunteer', () {
    final json = {
      'id': 'v1',
      'national_id': '1100700372990',
      'name': 'สมชาย ใจดี',
      'phone': '0812345678',
      'auth_user_id': 'auth-123',
    };

    test('fromJson creates correct instance', () {
      final v = Volunteer.fromJson(json);
      expect(v.id, 'v1');
      expect(v.nationalId, '1100700372990');
      expect(v.name, 'สมชาย ใจดี');
      expect(v.phone, '0812345678');
      expect(v.authUserId, 'auth-123');
    });

    test('toJson produces correct map', () {
      final v = Volunteer.fromJson(json);
      final output = v.toJson();
      expect(output['id'], 'v1');
      expect(output['national_id'], '1100700372990');
      expect(output['name'], 'สมชาย ใจดี');
      expect(output['phone'], '0812345678');
      expect(output['auth_user_id'], 'auth-123');
    });

    test('fromJson handles null optional fields', () {
      final minJson = {
        'id': 'v2',
        'national_id': '1234567890121',
        'name': 'ทดสอบ',
      };
      final v = Volunteer.fromJson(minJson);
      expect(v.phone, isNull);
      expect(v.authUserId, isNull);
    });

    test('roundtrip fromJson -> toJson preserves data', () {
      final v = Volunteer.fromJson(json);
      final output = v.toJson();
      final v2 = Volunteer.fromJson(output);
      expect(v2.id, v.id);
      expect(v2.nationalId, v.nationalId);
      expect(v2.name, v.name);
      expect(v2.phone, v.phone);
      expect(v2.authUserId, v.authUserId);
    });
  });

  group('House', () {
    final json = {
      'id': 'h1',
      'house_number': '123/4',
      'village_no': 5,
      'volunteer_id': 'v1',
      'latitude': 14.5,
      'longitude': 100.5,
      'photo_url': 'https://example.com/photo.jpg',
    };

    test('fromJson creates correct instance', () {
      final h = House.fromJson(json);
      expect(h.id, 'h1');
      expect(h.houseNumber, '123/4');
      expect(h.villageNo, 5);
      expect(h.volunteerId, 'v1');
      expect(h.latitude, 14.5);
      expect(h.longitude, 100.5);
      expect(h.photoUrl, 'https://example.com/photo.jpg');
    });

    test('toJson produces correct map', () {
      final h = House.fromJson(json);
      final output = h.toJson();
      expect(output['house_number'], '123/4');
      expect(output['village_no'], 5);
      expect(output['latitude'], 14.5);
    });

    test('fromJson handles null GPS and photo', () {
      final minJson = {
        'id': 'h2',
        'house_number': '99',
        'village_no': 1,
        'volunteer_id': 'v1',
      };
      final h = House.fromJson(minJson);
      expect(h.latitude, isNull);
      expect(h.longitude, isNull);
      expect(h.photoUrl, isNull);
    });

    test('copyWith replaces fields correctly', () {
      final h = House.fromJson(json);
      final updated = h.copyWith(latitude: 15.0, longitude: 101.0);
      expect(updated.latitude, 15.0);
      expect(updated.longitude, 101.0);
      expect(updated.id, h.id);
      expect(updated.houseNumber, h.houseNumber);
    });

    test('HouseWithStats.fromHouse creates correct instance', () {
      final h = House.fromJson(json);
      final hws = HouseWithStats.fromHouse(
        h,
        totalResidents: 5,
        surveyedCount: 3,
        passedCount: 2,
        failedCount: 1,
      );
      expect(hws.totalResidents, 5);
      expect(hws.surveyedCount, 3);
      expect(hws.passedCount, 2);
      expect(hws.failedCount, 1);
      expect(hws.id, 'h1');
      expect(hws.houseNumber, '123/4');
    });
  });

  group('Resident', () {
    final json = {
      'id': 'r1',
      'national_id': '1100700372990',
      'prefix': 'นาย',
      'first_name': 'สมชาย',
      'last_name': 'ใจดี',
      'birth_date': '1990-05-15',
      'gender': 'male',
      'house_id': 'h1',
      'relationship': 'หัวหน้าครัวเรือน',
      'disease': 'เบาหวาน',
    };

    test('fromJson creates correct instance', () {
      final r = Resident.fromJson(json);
      expect(r.id, 'r1');
      expect(r.nationalId, '1100700372990');
      expect(r.prefix, 'นาย');
      expect(r.firstName, 'สมชาย');
      expect(r.lastName, 'ใจดี');
      expect(r.birthDate, '1990-05-15');
      expect(r.gender, 'male');
      expect(r.houseId, 'h1');
      expect(r.relationship, 'หัวหน้าครัวเรือน');
      expect(r.disease, 'เบาหวาน');
    });

    test('fullName getter returns correct format', () {
      final r = Resident.fromJson(json);
      expect(r.fullName, 'นายสมชาย ใจดี');
    });

    test('toJson produces correct map', () {
      final r = Resident.fromJson(json);
      final output = r.toJson();
      expect(output['first_name'], 'สมชาย');
      expect(output['gender'], 'male');
    });

    test('fromJson handles null disease', () {
      final minJson = Map<String, dynamic>.from(json);
      minJson.remove('disease');
      final r = Resident.fromJson(minJson);
      expect(r.disease, isNull);
    });

    test('ResidentWithAge.fromResident creates correct instance', () {
      final r = Resident.fromJson(json);
      final rwa = ResidentWithAge.fromResident(
        r,
        age: 34,
        ageGroup: '19-59',
        hasRecord: true,
      );
      expect(rwa.age, 34);
      expect(rwa.ageGroup, '19-59');
      expect(rwa.hasRecord, isTrue);
      expect(rwa.fullName, 'นายสมชาย ใจดี');
    });
  });

  group('HealthRecord', () {
    final json = {
      'id': 'hr1',
      'resident_id': 'r1',
      'house_id': 'h1',
      'record_date': '2024-01-15',
      'age_group': '19-59',
      'weight': 70.0,
      'height': 170.0,
      'bmi': 24.2,
      'weight_criteria': null,
      'height_criteria': null,
      'weight_for_height': null,
      'vaccination': null,
      'development': null,
      'iron_supplement': null,
      'oral_health': null,
      'alcohol': null,
      'smoking': null,
      'drug_use': null,
      'diabetes': 'no',
      'hypertension': 'no',
      'dependency': 'independent',
      'passed_criteria': true,
      'notes': 'สุขภาพดี',
    };

    test('fromJson creates correct instance', () {
      final hr = HealthRecord.fromJson(json);
      expect(hr.id, 'hr1');
      expect(hr.residentId, 'r1');
      expect(hr.houseId, 'h1');
      expect(hr.recordDate, '2024-01-15');
      expect(hr.ageGroup, '19-59');
      expect(hr.weight, 70.0);
      expect(hr.height, 170.0);
      expect(hr.bmi, 24.2);
      expect(hr.diabetes, 'no');
      expect(hr.hypertension, 'no');
      expect(hr.dependency, 'independent');
      expect(hr.passedCriteria, isTrue);
      expect(hr.notes, 'สุขภาพดี');
    });

    test('toJson produces correct map', () {
      final hr = HealthRecord.fromJson(json);
      final output = hr.toJson();
      expect(output['resident_id'], 'r1');
      expect(output['weight'], 70.0);
      expect(output['bmi'], 24.2);
      expect(output['passed_criteria'], isTrue);
    });

    test('fromJson handles child record (0-5)', () {
      final childJson = {
        'id': 'hr2',
        'resident_id': 'r2',
        'house_id': 'h1',
        'record_date': '2024-01-15',
        'age_group': '0-5',
        'weight': 12.5,
        'height': 85.0,
        'bmi': null,
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'weight_for_height': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
        'iron_supplement': 'received',
        'oral_health': null,
        'alcohol': null,
        'smoking': null,
        'drug_use': null,
        'diabetes': null,
        'hypertension': null,
        'dependency': null,
        'passed_criteria': true,
        'notes': null,
      };
      final hr = HealthRecord.fromJson(childJson);
      expect(hr.ageGroup, '0-5');
      expect(hr.weightCriteria, 'normal');
      expect(hr.vaccination, 'complete');
      expect(hr.development, 'normal');
      expect(hr.ironSupplement, 'received');
    });

    test('copyWith replaces specific fields', () {
      final hr = HealthRecord.fromJson(json);
      final updated = hr.copyWith(weight: 75.0, notes: 'updated');
      expect(updated.weight, 75.0);
      expect(updated.notes, 'updated');
      expect(updated.id, hr.id);
      expect(updated.height, hr.height);
    });

    test('roundtrip fromJson -> toJson preserves data', () {
      final hr = HealthRecord.fromJson(json);
      final output = hr.toJson();
      final hr2 = HealthRecord.fromJson(output);
      expect(hr2.id, hr.id);
      expect(hr2.weight, hr.weight);
      expect(hr2.bmi, hr.bmi);
      expect(hr2.diabetes, hr.diabetes);
      expect(hr2.passedCriteria, hr.passedCriteria);
    });
  });

  group('DashboardStats', () {
    test('constructor creates correct instance', () {
      final stats = DashboardStats(
        totalResidents: 200,
        surveyedCount: 150,
        coveragePercent: 75,
        byAgeGroup: const [],
        byVillage: const [],
      );
      expect(stats.totalResidents, 200);
      expect(stats.surveyedCount, 150);
      expect(stats.coveragePercent, 75);
      expect(stats.byAgeGroup, isEmpty);
      expect(stats.byVillage, isEmpty);
    });

    test('with nested AgeGroupStats and VillageStats', () {
      final stats = DashboardStats(
        totalResidents: 100,
        surveyedCount: 80,
        coveragePercent: 80,
        byAgeGroup: const [
          AgeGroupStats(ageGroup: '0-5', total: 20, passed: 15, failed: 5, passedPercent: 75),
          AgeGroupStats(ageGroup: '60+', total: 10, passed: 8, failed: 2, passedPercent: 80),
        ],
        byVillage: const [
          VillageStats(villageNo: 1, totalHouses: 10, surveyedHouses: 8, passedHouses: 6, failedHouses: 2, passedPercent: 75),
        ],
      );
      expect(stats.byAgeGroup.length, 2);
      expect(stats.byAgeGroup[0].ageGroup, '0-5');
      expect(stats.byAgeGroup[1].passedPercent, 80);
      expect(stats.byVillage.length, 1);
      expect(stats.byVillage[0].villageNo, 1);
    });
  });

  group('AgeGroupStats', () {
    test('constructor creates correct instance', () {
      const ags = AgeGroupStats(
        ageGroup: '0-5',
        total: 30,
        passed: 25,
        failed: 5,
        passedPercent: 83,
      );
      expect(ags.ageGroup, '0-5');
      expect(ags.total, 30);
      expect(ags.passed, 25);
      expect(ags.failed, 5);
      expect(ags.passedPercent, 83);
    });
  });

  group('VillageStats', () {
    test('constructor creates correct instance', () {
      const vs = VillageStats(
        villageNo: 3,
        totalHouses: 20,
        surveyedHouses: 15,
        passedHouses: 12,
        failedHouses: 3,
        passedPercent: 80,
      );
      expect(vs.villageNo, 3);
      expect(vs.totalHouses, 20);
      expect(vs.surveyedHouses, 15);
      expect(vs.passedHouses, 12);
      expect(vs.failedHouses, 3);
      expect(vs.passedPercent, 80);
    });
  });
}
