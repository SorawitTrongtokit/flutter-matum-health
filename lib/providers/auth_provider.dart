import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/volunteer.dart';
import '../services/auth_service.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(supabaseClientProvider),
    ref.watch(secureStorageProvider),
  );
});

/// Holds the current volunteer state (null = not logged in).
final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AsyncValue<Volunteer?>>((ref) {
  return AuthStateNotifier(ref.watch(authServiceProvider));
});

class AuthStateNotifier extends StateNotifier<AsyncValue<Volunteer?>> {
  final AuthService _authService;

  AuthStateNotifier(this._authService)
      : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final volunteer = await _authService.restoreSession();
      state = AsyncValue.data(volunteer);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String nationalId, String phone) async {
    state = const AsyncValue.loading();
    try {
      final volunteer = await _authService.login(nationalId, phone);
      state = AsyncValue.data(volunteer);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  Volunteer? get currentVolunteer => state.valueOrNull;
}
