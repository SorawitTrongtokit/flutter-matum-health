import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/volunteer.dart';
import '../models/house.dart';
import '../models/resident.dart';
import '../models/health_record.dart';
import '../models/dashboard_stats.dart';
import '../utils/calculations.dart';

/// Supabase data service – ported from src/lib/store.ts
class SupabaseService {
  final SupabaseClient _client;

  SupabaseService(this._client);

  // --------------- Pagination helper ---------------

  Future<List<Map<String, dynamic>>> fetchAllRows(
    String table, {
    String select = '*',
    String? orderBy,
  }) async {
    const pageSize = 1000;
    List<Map<String, dynamic>> all = [];
    int from = 0;
    bool hasMore = true;

    while (hasMore) {
      var query = _client
          .from(table)
          .select(select)
          .range(from, from + pageSize - 1);

      if (orderBy != null) {
        query = query.order(orderBy);
      }

      final data = await query;
      if (data.isNotEmpty) {
        all.addAll(List<Map<String, dynamic>>.from(data));
        from += pageSize;
        hasMore = data.length == pageSize;
      } else {
        hasMore = false;
      }
    }
    return all;
  }

  // --------------- VOLUNTEERS ---------------

  Future<List<Volunteer>> getAllVolunteers() async {
    final data = await _client.from('volunteers').select().order('name');
    return data.map((e) => Volunteer.fromJson(e)).toList();
  }

  // --------------- HOUSES ---------------

  Future<List<HouseWithStats>> getMyHouses(String volunteerId) async {
    final houses = await _client
        .from('houses')
        .select()
        .eq('volunteer_id', volunteerId);

    final results = <HouseWithStats>[];

    for (final houseJson in houses) {
      final house = House.fromJson(houseJson);

      final residents =
          await _client.from('residents').select().eq('house_id', house.id);

      final records = await _client
          .from('health_records')
          .select('resident_id, passed_criteria')
          .eq('house_id', house.id);

      final passedCount =
          records.where((r) => r['passed_criteria'] == true).length;
      final failedCount =
          records.where((r) => r['passed_criteria'] == false).length;

      results.add(HouseWithStats.fromHouse(
        house,
        totalResidents: residents.length,
        surveyedCount: records.length,
        passedCount: passedCount,
        failedCount: failedCount,
      ));
    }

    return results;
  }

  Future<House?> getHouseById(String houseId) async {
    final data =
        await _client.from('houses').select().eq('id', houseId).maybeSingle();
    if (data == null) return null;
    return House.fromJson(data);
  }

  Future<bool> updateHouseLocation(
    String houseId,
    double latitude,
    double longitude,
  ) async {
    try {
      await _client.from('houses').update({
        'latitude': latitude,
        'longitude': longitude,
      }).eq('id', houseId);
      return true;
    } catch (_) {
      return false;
    }
  }

  // --------------- RESIDENTS ---------------

  Future<List<ResidentWithAge>> getResidentsByHouseId(String houseId) async {
    final residents =
        await _client.from('residents').select().eq('house_id', houseId);

    final records = await _client
        .from('health_records')
        .select('resident_id')
        .eq('house_id', houseId);

    final recordIds = records.map((r) => r['resident_id'] as String).toSet();

    return residents.map((json) {
      final r = Resident.fromJson(json);
      final age = calculateAge(r.birthDate);
      final ageGroup = getAgeGroup(age);
      return ResidentWithAge.fromResident(
        r,
        age: age,
        ageGroup: ageGroup,
        hasRecord: recordIds.contains(r.id),
      );
    }).toList();
  }

  Future<Resident?> getResidentById(String residentId) async {
    final data = await _client
        .from('residents')
        .select()
        .eq('id', residentId)
        .maybeSingle();
    if (data == null) return null;
    return Resident.fromJson(data);
  }

  // --------------- HEALTH RECORDS ---------------

  Future<bool> saveHealthRecord(HealthRecord record) async {
    try {
      await _client.from('health_records').upsert(record.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<HealthRecord?> getHealthRecord(String residentId) async {
    final data = await _client
        .from('health_records')
        .select()
        .eq('resident_id', residentId)
        .maybeSingle();
    if (data == null) return null;
    return HealthRecord.fromJson(data);
  }

  Future<List<HealthRecord>> getAllHealthRecords() async {
    final data = await fetchAllRows('health_records');
    return data.map((e) => HealthRecord.fromJson(e)).toList();
  }

  // --------------- DASHBOARD STATS ---------------

  Future<DashboardStats> getDashboardStats() async {
    final allResidents =
        await fetchAllRows('residents', select: 'id, birth_date, house_id');
    final allHouses =
        await fetchAllRows('houses', select: 'id, village_no');
    final allRecords = await fetchAllRows('health_records',
        select: 'id, resident_id, house_id, age_group, passed_criteria');

    final totalResidents = allResidents.length;
    final surveyedCount = allRecords.length;
    final coveragePercent = totalResidents > 0
        ? ((surveyedCount / totalResidents) * 100).round()
        : 0;

    // House → village mapping
    final houseToVillage = <String, int>{};
    for (final h in allHouses) {
      houseToVillage[h['id'] as String] = h['village_no'] as int;
    }

    // Age group stats
    const ageGroups = ['0-5', '6-14', '15-18', '19-59', '60+'];
    final byAgeGroup = ageGroups.map((ag) {
      final residentsInGroup = allResidents.where((r) {
        final age = calculateAge(r['birth_date'] as String);
        return getAgeGroup(age) == ag;
      }).toList();

      final recordsInGroup =
          allRecords.where((hr) => hr['age_group'] == ag).toList();
      final passed =
          recordsInGroup.where((hr) => hr['passed_criteria'] == true).length;
      final failed =
          recordsInGroup.where((hr) => hr['passed_criteria'] == false).length;

      return AgeGroupStats(
        ageGroup: ag,
        total: residentsInGroup.length,
        passed: passed,
        failed: failed,
        passedPercent: recordsInGroup.isNotEmpty
            ? ((passed / recordsInGroup.length) * 100).round()
            : 0,
      );
    }).toList();

    // Village stats
    final villageNumbers =
        allHouses.map((h) => h['village_no'] as int).toSet().toList()..sort();

    final residentRecordMap = <String, bool?>{};
    for (final hr in allRecords) {
      residentRecordMap[hr['resident_id'] as String] =
          hr['passed_criteria'] as bool?;
    }

    final houseResidentsMap = <String, List<String>>{};
    for (final r in allResidents) {
      final houseId = r['house_id'] as String;
      houseResidentsMap.putIfAbsent(houseId, () => []).add(r['id'] as String);
    }

    final byVillage = villageNumbers.map((villageNo) {
      final housesInVillage =
          allHouses.where((h) => h['village_no'] == villageNo).toList();
      final totalHouses = housesInVillage.length;

      int surveyedHouses = 0;
      int passedHouses = 0;
      int failedHouses = 0;

      for (final house in housesInVillage) {
        final houseId = house['id'] as String;
        final residentIds = houseResidentsMap[houseId] ?? [];
        final surveyedResidents =
            residentIds.where((rid) => residentRecordMap.containsKey(rid)).toList();

        if (surveyedResidents.isNotEmpty) {
          surveyedHouses++;
          final anyFailed =
              surveyedResidents.any((rid) => residentRecordMap[rid] == false);
          final allPassed =
              surveyedResidents.every((rid) => residentRecordMap[rid] == true);

          if (anyFailed) {
            failedHouses++;
          } else if (allPassed) {
            passedHouses++;
          }
        }
      }

      return VillageStats(
        villageNo: villageNo,
        totalHouses: totalHouses,
        surveyedHouses: surveyedHouses,
        passedHouses: passedHouses,
        failedHouses: failedHouses,
        passedPercent: surveyedHouses > 0
            ? ((passedHouses / surveyedHouses) * 100).round()
            : 0,
      );
    }).toList();

    return DashboardStats(
      totalResidents: totalResidents,
      surveyedCount: surveyedCount,
      coveragePercent: coveragePercent,
      byAgeGroup: byAgeGroup,
      byVillage: byVillage,
    );
  }

  // --------------- HOUSE MAP DATA ---------------

  Future<List<HouseMapData>> getHouseMapData() async {
    final houses = await fetchAllRows('houses');
    final residents = await fetchAllRows('residents',
        select: 'id, house_id, prefix, first_name, last_name, relationship');
    final records = await fetchAllRows('health_records',
        select: 'resident_id, passed_criteria, dependency');

    if (houses.isEmpty) return [];

    final residentsByHouse = <String, List<Map<String, dynamic>>>{};
    for (final r in residents) {
      final houseId = r['house_id'] as String;
      residentsByHouse.putIfAbsent(houseId, () => []).add(r);
    }

    final recordMap = <String, Map<String, dynamic>>{};
    for (final r in records) {
      recordMap[r['resident_id'] as String] = r;
    }

    return houses.map((house) {
      final houseId = house['id'] as String;
      final houseResidents = residentsByHouse[houseId] ?? [];
      final totalResidents = houseResidents.length;
      final surveyedCount =
          houseResidents.where((r) => recordMap.containsKey(r['id'])).length;

      String status = 'not_surveyed';
      if (surveyedCount > 0 && surveyedCount < totalResidents) {
        status = 'partial';
      } else if (surveyedCount > 0) {
        status = 'complete';
      }

      // Find head of house
      final head = houseResidents.cast<Map<String, dynamic>?>().firstWhere(
            (r) => r?['relationship'] == 'เจ้าบ้าน',
            orElse: () => houseResidents.isNotEmpty ? houseResidents[0] : null,
          );
      final headOfHouse = head != null
          ? '${head['prefix']}${head['first_name']} ${head['last_name']}'
          : 'ไม่ระบุ';

      final residentsList = houseResidents.map((r) {
        final rid = r['id'] as String;
        String residentStatus = 'not_surveyed';
        String? dependency;

        if (recordMap.containsKey(rid)) {
          final record = recordMap[rid]!;
          if (record['passed_criteria'] == true) {
            residentStatus = 'passed';
          } else if (record['passed_criteria'] == false) {
            residentStatus = 'failed';
          } else {
            residentStatus = 'other';
          }
          dependency = record['dependency'] as String?;
        }

        return ResidentMapInfo(
          id: rid,
          name: '${r['prefix']}${r['first_name']} ${r['last_name']}',
          relationship: r['relationship'] as String,
          status: residentStatus,
          dependency: dependency,
        );
      }).toList();

      return HouseMapData(
        id: houseId,
        houseNumber: house['house_number'] as String,
        villageNo: house['village_no'] as int,
        latitude: (house['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (house['longitude'] as num?)?.toDouble() ?? 0,
        totalResidents: totalResidents,
        surveyedCount: surveyedCount,
        status: status,
        headOfHouse: headOfHouse,
        residents: residentsList,
      );
    }).toList();
  }
}
