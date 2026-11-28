import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/auth_repository.dart';

/// Enum status autentikasi pada [AuthProvider].
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Provider pengelola status autentikasi pemilik kos (T14).
///
/// Mengelola status login, logout, objek [User] aktif, status loading,
/// serta pesan kesalahan autentikasi yang ramah pengguna.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  StreamSubscription<AuthState>? _authStateSubscription;

  User? _currentUser;
  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;

  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository() {
    _initialize();
  }

  /// Objek [User] Supabase yang sedang login saat ini (null jika belum login).
  User? get currentUser => _currentUser;

  /// Status autentikasi saat ini.
  AuthStatus get status => _status;

  /// Pesan kesalahan terakhir (null jika tidak ada kesalahan).
  String? get errorMessage => _errorMessage;

  /// Mengembalikan true jika terdapat sesi login aktif.
  bool get isAuthenticated => _currentUser != null;

  /// Mengembalikan true jika proses autentikasi sedang berjalan.
  bool get isLoading => _status == AuthStatus.loading;

  /// Mengembalikan true jika terjadi kesalahan pada proses autentikasi.
  bool get isError => _status == AuthStatus.error;

  /// Mengembalikan true jika provider berada pada state awal.
  bool get isInitial => _status == AuthStatus.initial;

  /// ID pemilik kos yang sedang login, atau string kosong jika belum login.
  String get currentUserId => _currentUser?.id ?? '';

  /// Inisialisasi awal membaca sesi user dan mendengarkan stream perubahan auth.
  void _initialize() {
    try {
      _currentUser = _authRepository.getCurrentUser();
      _status = _currentUser != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } catch (_) {
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
    }

    try {
      _authStateSubscription =
          _authRepository.authStateChanges.listen((authState) {
        _handleAuthStateChange(authState);
      });
    } catch (_) {
      // Stream listen diabaikan jika berjalan di lingkungan tanpa Supabase runtime aktif
    }
  }

  void _handleAuthStateChange(AuthState authState) {
    final newUser = authState.session?.user ?? _authRepository.getCurrentUser();
    if (_currentUser?.id != newUser?.id) {
      _currentUser = newUser;
      _status = _currentUser != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  /// Melakukan login pemilik kos dengan [email] dan [password].
  ///
  /// Mengembalikan `true` jika login berhasil, atau `false` jika gagal.
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authRepository.login(
        email: email,
        password: password,
      );
      _currentUser = response.user ?? _authRepository.getCurrentUser();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on AuthRepositoryException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Terjadi kesalahan saat masuk. Silakan coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Melakukan registrasi pemilik kos baru dengan [email] dan [password].
  ///
  /// Mengembalikan `true` jika registrasi berhasil, atau `false` jika gagal.
  Future<bool> register(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authRepository.register(
        email: email,
        password: password,
      );
      _currentUser = response.user ?? _authRepository.getCurrentUser();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on AuthRepositoryException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Terjadi kesalahan saat mendaftar. Silakan coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Melakukan logout pemilik kos dari sesi aktif.
  ///
  /// Mengembalikan `true` jika logout berhasil, atau `false` jika gagal.
  Future<bool> logout() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.logout();
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on AuthRepositoryException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Terjadi kesalahan saat logout.';
      notifyListeners();
      return false;
    }
  }

  /// Menghapus pesan kesalahan dan mengembalikan status ke kondisi autentikasi yang sesuai.
  void clearError() {
    if (_errorMessage != null || _status == AuthStatus.error) {
      _errorMessage = null;
      _status = _currentUser != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
