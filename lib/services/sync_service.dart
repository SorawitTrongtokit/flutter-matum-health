import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/app_database.dart';

/// Handles offline-first sync: saves locally first, then pushes to Supabase.
class SyncService {
  final SupabaseClient _supabase;
  final AppDatabase _db;
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isSyncing = false;

  SyncService(this._supabase, this._db, this._connectivity);

  /// Start listening for connectivity changes and auto-sync.
  void startListening() {
    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        syncPendingRecords();
      }
    });
  }

  void stopListening() {
    _connectivitySub?.cancel();
  }

  /// Check if device is currently online.
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  // --------------- CACHE: Pull from Supabase → Local ---------------

  /// Pull volunteer's houses and their residents into local cache.
  Future<void> cacheVolunteerData(String volunteerId) async {
    try {
      // Fetch houses
      final housesData = await _supabase
          .from('houses')
          .select()
          .eq('volunteer_id', volunteerId);

      await _db.clearLocalHouses();
      for (final h in housesData) {
        await _db.upsertLocalHouse(LocalHouse(
          id: h['id'] as String,
          houseNumber: h['house_number'] as String,
          villageNo: h['village_no'] as int,
          volunteerId: h['volunteer_id'] as String,
          latitude: (h['latitude'] as num?)?.toDouble(),
          longitude: (h['longitude'] as num?)?.toDouble(),
        ));
      }

      // Fetch residents for each house
      final houseIds = housesData.map((h) => h['id'] as String).toList();
      if (houseIds.isNotEmpty) {
        await _db.clearLocalResidents();
        for (final houseId in houseIds) {
          final residentsData = await _supabase
              .from('residents')
              .select()
              .eq('house_id', houseId);

          for (final r in residentsData) {
            await _db.upsertLocalResident(LocalResident(
              id: r['id'] as String,
              nationalId: r['national_id'] as String,
              prefix: r['prefix'] as String,
              firstName: r['first_name'] as String,
              lastName: r['last_name'] as String,
              birthDate: r['birth_date'] as String,
              gender: r['gender'] as String,
              houseId: r['house_id'] as String,
              relationship: r['relationship'] as String,
              disease: r['disease'] as String?,
            ));
          }

          // Fetch existing health records
          final recordsData = await _supabase
              .from('health_records')
              .select()
              .eq('house_id', houseId);

          for (final rec in recordsData) {
            await _db.upsertLocalHealthRecord(
              _healthRecordFromJson(rec),
              synced: true,
            );
          }
        }
      }
    } catch (e) {
      // Silently fail - we still have whatever was cached before
      print('Cache sync failed: $e');
    }
  }

  // --------------- SYNC: Push local → Supabase ---------------

  /// Push all pending (unsynced) health records to Supabase.
  Future<int> syncPendingRecords() async {
    if (_isSyncing) return 0;
    if (!await isOnline) return 0;

    _isSyncing = true;
    int syncedCount = 0;

    try {
      final pending = await _db.getPendingSyncRecords();

      for (final record in pending) {
        try {
          await _supabase.from('health_records').upsert(record.toJson());
          await _db.markRecordSynced(record.id);
          syncedCount++;
        } catch (e) {
          print('Failed to sync record ${record.id}: $e');
        }
      }
    } finally {
      _isSyncing = false;
    }

    return syncedCount;
  }

  /// Save a health record locally and try to sync immediately.
  Future<bool> saveHealthRecord(Map<String, dynamic> recordJson) async {
    // Always save locally first
    final localRecord = _healthRecordFromJson(recordJson);
    await _db.upsertLocalHealthRecord(localRecord, synced: false);

    // Try to sync immediately if online
    if (await isOnline) {
      try {
        await _supabase.from('health_records').upsert(recordJson);
        await _db.markRecordSynced(recordJson['id'] as String);
        return true;
      } catch (_) {
        // Will be synced later
        return false;
      }
    }

    return false;
  }

  /// Save house GPS location and try to sync.
  Future<bool> saveHouseLocation(
    String houseId,
    double latitude,
    double longitude,
  ) async {
    // Update local cache
    await _db.updateLocalHouseLocation(houseId, latitude, longitude);

    // Try remote update
    if (await isOnline) {
      try {
        await _supabase.from('houses').update({
          'latitude': latitude,
          'longitude': longitude,
        }).eq('id', houseId);
        return true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  LocalHealthRecord _healthRecordFromJson(Map<String, dynamic> json) {
    return LocalHealthRecord(
      id: json['id'] as String,
      residentId: json['resident_id'] as String,
      houseId: json['house_id'] as String,
      recordDate: json['record_date'] as String,
      ageGroup: json['age_group'] as String,
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      bmi: (json['bmi'] as num?)?.toDouble(),
      weightCriteria: json['weight_criteria'] as String?,
      heightCriteria: json['height_criteria'] as String?,
      weightForHeight: json['weight_for_height'] as String?,
      vaccination: json['vaccination'] as String?,
      development: json['development'] as String?,
      ironSupplement: json['iron_supplement'] as String?,
      oralHealth: json['oral_health'] as String?,
      alcohol: json['alcohol'] as String?,
      smoking: json['smoking'] as String?,
      drugUse: json['drug_use'] as String?,
      diabetes: json['diabetes'] as String?,
      hypertension: json['hypertension'] as String?,
      dependency: json['dependency'] as String?,
      passedCriteria: json['passed_criteria'] as bool?,
      notes: json['notes'] as String?,
      synced: false,
    );
  }
}
