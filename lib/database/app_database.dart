import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// --------------- Tables ---------------

class LocalHouses extends Table {
  TextColumn get id => text()();
  TextColumn get houseNumber => text()();
  IntColumn get villageNo => integer()();
  TextColumn get volunteerId => text()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalResidents extends Table {
  TextColumn get id => text()();
  TextColumn get nationalId => text()();
  TextColumn get prefix => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get birthDate => text()();
  TextColumn get gender => text()();
  TextColumn get houseId => text()();
  TextColumn get relationship => text()();
  TextColumn get disease => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalHealthRecords extends Table {
  TextColumn get id => text()();
  TextColumn get residentId => text()();
  TextColumn get houseId => text()();
  TextColumn get recordDate => text()();
  TextColumn get ageGroup => text()();
  RealColumn get weight => real()();
  RealColumn get height => real()();
  RealColumn get bmi => real().nullable()();
  TextColumn get weightCriteria => text().nullable()();
  TextColumn get heightCriteria => text().nullable()();
  TextColumn get weightForHeight => text().nullable()();
  TextColumn get vaccination => text().nullable()();
  TextColumn get development => text().nullable()();
  TextColumn get ironSupplement => text().nullable()();
  TextColumn get oralHealth => text().nullable()();
  TextColumn get alcohol => text().nullable()();
  TextColumn get smoking => text().nullable()();
  TextColumn get drugUse => text().nullable()();
  TextColumn get diabetes => text().nullable()();
  TextColumn get hypertension => text().nullable()();
  TextColumn get dependency => text().nullable()();
  BoolColumn get passedCriteria => boolean().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// --------------- Database ---------------

@DriftDatabase(tables: [LocalHouses, LocalResidents, LocalHealthRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // --- Houses ---

  Future<void> clearLocalHouses() async {
    await delete(localHouses).go();
  }

  Future<void> upsertLocalHouse(LocalHouse house) async {
    await into(localHouses).insertOnConflictUpdate(LocalHousesCompanion.insert(
      id: house.id,
      houseNumber: house.houseNumber,
      villageNo: house.villageNo,
      volunteerId: house.volunteerId,
      latitude: Value(house.latitude),
      longitude: Value(house.longitude),
    ));
  }

  Future<List<LocalHouse>> getLocalHouses(String volunteerId) async {
    return (select(localHouses)
          ..where((t) => t.volunteerId.equals(volunteerId)))
        .get();
  }

  Future<LocalHouse?> getLocalHouseById(String houseId) async {
    return (select(localHouses)..where((t) => t.id.equals(houseId)))
        .getSingleOrNull();
  }

  Future<void> updateLocalHouseLocation(
    String houseId,
    double lat,
    double lng,
  ) async {
    await (update(localHouses)..where((t) => t.id.equals(houseId))).write(
      LocalHousesCompanion(
        latitude: Value(lat),
        longitude: Value(lng),
      ),
    );
  }

  // --- Residents ---

  Future<void> clearLocalResidents() async {
    await delete(localResidents).go();
  }

  Future<void> upsertLocalResident(LocalResident resident) async {
    await into(localResidents)
        .insertOnConflictUpdate(LocalResidentsCompanion.insert(
      id: resident.id,
      nationalId: resident.nationalId,
      prefix: resident.prefix,
      firstName: resident.firstName,
      lastName: resident.lastName,
      birthDate: resident.birthDate,
      gender: resident.gender,
      houseId: resident.houseId,
      relationship: resident.relationship,
      disease: Value(resident.disease),
    ));
  }

  Future<List<LocalResident>> getLocalResidentsByHouse(
      String houseId) async {
    return (select(localResidents)
          ..where((t) => t.houseId.equals(houseId)))
        .get();
  }

  Future<LocalResident?> getLocalResidentById(String residentId) async {
    return (select(localResidents)..where((t) => t.id.equals(residentId)))
        .getSingleOrNull();
  }

  // --- Health Records ---

  Future<void> upsertLocalHealthRecord(
    LocalHealthRecord record, {
    required bool synced,
  }) async {
    await into(localHealthRecords)
        .insertOnConflictUpdate(LocalHealthRecordsCompanion.insert(
      id: record.id,
      residentId: record.residentId,
      houseId: record.houseId,
      recordDate: record.recordDate,
      ageGroup: record.ageGroup,
      weight: record.weight,
      height: record.height,
      bmi: Value(record.bmi),
      weightCriteria: Value(record.weightCriteria),
      heightCriteria: Value(record.heightCriteria),
      weightForHeight: Value(record.weightForHeight),
      vaccination: Value(record.vaccination),
      development: Value(record.development),
      ironSupplement: Value(record.ironSupplement),
      oralHealth: Value(record.oralHealth),
      alcohol: Value(record.alcohol),
      smoking: Value(record.smoking),
      drugUse: Value(record.drugUse),
      diabetes: Value(record.diabetes),
      hypertension: Value(record.hypertension),
      dependency: Value(record.dependency),
      passedCriteria: Value(record.passedCriteria),
      notes: Value(record.notes),
      synced: Value(synced),
    ));
  }

  Future<List<LocalHealthRecord>> getPendingSyncRecords() async {
    return (select(localHealthRecords)
          ..where((t) => t.synced.equals(false)))
        .get();
  }

  Future<void> markRecordSynced(String recordId) async {
    await (update(localHealthRecords)..where((t) => t.id.equals(recordId)))
        .write(const LocalHealthRecordsCompanion(synced: Value(true)));
  }

  Future<LocalHealthRecord?> getLocalHealthRecord(
      String residentId) async {
    return (select(localHealthRecords)
          ..where((t) => t.residentId.equals(residentId)))
        .getSingleOrNull();
  }

  Future<List<LocalHealthRecord>> getLocalHealthRecordsByHouse(
      String houseId) async {
    return (select(localHealthRecords)
          ..where((t) => t.houseId.equals(houseId)))
        .get();
  }

  Future<int> getPendingSyncCount() async {
    final result = await (select(localHealthRecords)
          ..where((t) => t.synced.equals(false)))
        .get();
    return result.length;
  }

  /// Clear all local data (on logout)
  Future<void> clearAll() async {
    await delete(localHouses).go();
    await delete(localResidents).go();
    await delete(localHealthRecords).go();
  }
}

// Helper to convert LocalHealthRecord to JSON for Supabase upsert
extension LocalHealthRecordToJson on LocalHealthRecord {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'resident_id': residentId,
      'house_id': houseId,
      'record_date': recordDate,
      'age_group': ageGroup,
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'weight_criteria': weightCriteria,
      'height_criteria': heightCriteria,
      'weight_for_height': weightForHeight,
      'vaccination': vaccination,
      'development': development,
      'iron_supplement': ironSupplement,
      'oral_health': oralHealth,
      'alcohol': alcohol,
      'smoking': smoking,
      'drug_use': drugUse,
      'diabetes': diabetes,
      'hypertension': hypertension,
      'dependency': dependency,
      'passed_criteria': passedCriteria,
      'notes': notes,
    };
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'healthy_family.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
