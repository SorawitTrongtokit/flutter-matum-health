import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/volunteer.dart';

class AuthService {
  final SupabaseClient _supabase;
  final FlutterSecureStorage _secureStorage;

  Volunteer? _currentVolunteer;

  AuthService(this._supabase, this._secureStorage);

  Volunteer? get currentVolunteer => _currentVolunteer;
  bool get isLoggedIn => _currentVolunteer != null;

  /// Attempt volunteer login with national ID and phone.
  /// Returns the volunteer on success, or throws on failure.
  Future<Volunteer> login(String nationalId, String phone) async {
    final cleanId = nationalId.replaceAll(RegExp(r'[\s-]'), '');
    final cleanPhone = phone
        .replaceAll(RegExp(r'[\s-]'), '')
        .replaceFirst(RegExp(r'^\+66'), '0')
        .replaceFirst(RegExp(r'^66'), '0');

    // Call Supabase Edge Function for rate-limited login
    final response = await _supabase.functions.invoke(
      'volunteer-login',
      body: {
        'national_id': cleanId,
        'phone': cleanPhone,
      },
    );

    if (response.status != 200) {
      final body = response.data as Map<String, dynamic>?;
      final error = body?['error'] as String? ?? 'เกิดข้อผิดพลาด กรุณาลองใหม่';
      throw AuthException(error);
    }

    final body = response.data as Map<String, dynamic>;
    final volunteerData = body['volunteer'] as Map<String, dynamic>;
    final accessToken = body['access_token'] as String?;
    final refreshToken = body['refresh_token'] as String?;

    // Set Supabase session if tokens provided
    if (accessToken != null && refreshToken != null) {
      await _supabase.auth.setSession(accessToken);
    }

    final volunteer = Volunteer.fromJson(volunteerData);
    _currentVolunteer = volunteer;

    // Persist session locally
    await _secureStorage.write(
      key: 'volunteer_session',
      value: jsonEncode({
        'id': volunteer.id,
        'name': volunteer.name,
        'national_id': volunteer.nationalId,
        'phone': volunteer.phone,
        'expires_at': DateTime.now()
            .add(const Duration(days: 30))
            .millisecondsSinceEpoch,
      }),
    );

    return volunteer;
  }

  /// Try to restore session from secure storage.
  Future<Volunteer?> restoreSession() async {
    if (_currentVolunteer != null) return _currentVolunteer;

    try {
      final sessionJson = await _secureStorage.read(key: 'volunteer_session');
      if (sessionJson == null) return null;

      final session = jsonDecode(sessionJson) as Map<String, dynamic>;
      final expiresAt = session['expires_at'] as int;

      if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
        await _secureStorage.delete(key: 'volunteer_session');
        return null;
      }

      // Fetch fresh volunteer data from Supabase
      final response = await _supabase
          .from('volunteers')
          .select()
          .eq('id', session['id'] as String)
          .maybeSingle();

      if (response == null) {
        await _secureStorage.delete(key: 'volunteer_session');
        return null;
      }

      _currentVolunteer = Volunteer.fromJson(response);
      return _currentVolunteer;
    } catch (_) {
      return null;
    }
  }

  /// Logout and clear all local session data.
  Future<void> logout() async {
    _currentVolunteer = null;
    await _secureStorage.delete(key: 'volunteer_session');
    try {
      await _supabase.auth.signOut();
    } catch (_) {
      // Ignore sign out errors
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}
