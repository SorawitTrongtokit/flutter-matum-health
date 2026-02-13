import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/app_database.dart';
import '../services/supabase_service.dart';
import '../services/sync_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(Supabase.instance.client);
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    Supabase.instance.client,
    ref.watch(appDatabaseProvider),
    ref.watch(connectivityProvider),
  );
});
