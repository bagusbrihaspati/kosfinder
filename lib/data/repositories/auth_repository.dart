import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception khusus untuk kesalahan pada [AuthRepository].
class AuthRepositoryException implements Exception {
  final String message;
  final dynamic originalError;

  const AuthRepositoryException(this.message, [this.originalError]);

  @override
  String toString() => 'AuthRepositoryException: $message';
}

/// Repository untuk abstraksi layanan Supabase Auth (T13).
class AuthRepository {
  final SupabaseClient? client;

  AuthRepository({this.client});

  SupabaseClient get _supabase => client ?? Supabase.instance.client;

  /// Mengambil objek pengguna Supabase yang sedang login saat ini.
  User? get currentUser {
    try {
      return _supabase.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Mengambil objek pengguna Supabase yang sedang login saat ini.
  User? getCurrentUser() => currentUser;

  /// Stream perubahan status autentikasi pengguna.
  Stream<AuthState> get authStateChanges {
    try {
      return _supabase.auth.onAuthStateChange;
    } catch (_) {
      return const Stream<AuthState>.empty();
    }
  }

  /// Melakukan login pemilik kos menggunakan email dan password.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthRepositoryException(
        _mapAuthErrorMessage(e.message),
        e,
      );
    } on SocketException catch (e) {
      throw AuthRepositoryException(
        'Koneksi gagal. Silakan coba lagi.',
        e,
      );
    } on AuthRepositoryException {
      rethrow;
    } catch (e) {
      if (_isNetworkError(e)) {
        throw AuthRepositoryException(
          'Koneksi gagal. Silakan coba lagi.',
          e,
        );
      }
      throw AuthRepositoryException(
        'Terjadi kesalahan saat masuk. Silakan coba lagi.',
        e,
      );
    }
  }

  /// Melakukan registrasi pemilik kos menggunakan email dan password.
  Future<AuthResponse> register({
    required String email,
    required String password,
  }) async {
    try {
      return await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthRepositoryException(
        _mapAuthErrorMessage(e.message),
        e,
      );
    } on SocketException catch (e) {
      throw AuthRepositoryException(
        'Koneksi gagal. Silakan coba lagi.',
        e,
      );
    } on AuthRepositoryException {
      rethrow;
    } catch (e) {
      if (_isNetworkError(e)) {
        throw AuthRepositoryException(
          'Koneksi gagal. Silakan coba lagi.',
          e,
        );
      }
      throw AuthRepositoryException(
        'Terjadi kesalahan saat mendaftar. Silakan coba lagi.',
        e,
      );
    }
  }

  /// Melakukan logout pemilik kos dari sesi Supabase Auth.
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } on AuthException catch (e) {
      throw AuthRepositoryException(
        _mapAuthErrorMessage(e.message),
        e,
      );
    } on SocketException catch (e) {
      throw AuthRepositoryException(
        'Koneksi gagal. Silakan coba lagi.',
        e,
      );
    } catch (e) {
      if (_isNetworkError(e)) {
        throw AuthRepositoryException(
          'Koneksi gagal. Silakan coba lagi.',
          e,
        );
      }
      throw AuthRepositoryException(
        'Terjadi kesalahan saat logout.',
        e,
      );
    }
  }

  /// Alias metode signIn untuk keselarasan dengan dokumen arsitektur.
  Future<AuthResponse> signIn(String email, String password) =>
      login(email: email, password: password);

  /// Alias metode signUp untuk keselarasan dengan dokumen arsitektur.
  Future<AuthResponse> signUp(String email, String password) =>
      register(email: email, password: password);

  /// Alias metode signOut untuk keselarasan dengan dokumen arsitektur.
  Future<void> signOut() => logout();

  bool _isNetworkError(dynamic error) {
    final str = error.toString().toLowerCase();
    return str.contains('socket') ||
        str.contains('network') ||
        str.contains('failed host lookup') ||
        str.contains('connection');
  }

  String _mapAuthErrorMessage(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Email atau kata sandi tidak valid.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('user_already_exists')) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    if (lower.contains('password should be at least')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return msg;
  }
}
