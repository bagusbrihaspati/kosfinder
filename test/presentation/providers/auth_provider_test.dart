import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:kosfinder/presentation/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRepository extends AuthRepository {
  User? mockUser;
  StreamController<AuthState>? authStateController;

  Future<AuthResponse> Function(String email, String password)? onLogin;
  Future<AuthResponse> Function(String email, String password)? onRegister;
  Future<void> Function()? onLogout;

  MockAuthRepository({
    this.mockUser,
    this.onLogin,
    this.onRegister,
    this.onLogout,
    this.authStateController,
  });

  @override
  User? getCurrentUser() => mockUser;

  @override
  User? get currentUser => mockUser;

  @override
  Stream<AuthState> get authStateChanges =>
      authStateController?.stream ?? const Stream<AuthState>.empty();

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    if (onLogin != null) {
      return onLogin!(email, password);
    }
    return AuthResponse(user: mockUser);
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
  }) async {
    if (onRegister != null) {
      return onRegister!(email, password);
    }
    return AuthResponse(user: mockUser);
  }

  @override
  Future<void> logout() async {
    if (onLogout != null) {
      return onLogout!();
    }
    mockUser = null;
  }
}

void main() {
  const dummyUser = User(
    id: 'owner-uuid-4321',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00.000Z',
    email: 'owner@kosfinder.com',
  );

  group('T14: AuthProvider Unit Tests', () {
    test('State awal saat user belum login harus unauthenticated', () {
      final mockRepo = MockAuthRepository(mockUser: null);
      final provider = AuthProvider(authRepository: mockRepo);

      expect(provider.status, equals(AuthStatus.unauthenticated));
      expect(provider.isAuthenticated, isFalse);
      expect(provider.isLoading, isFalse);
      expect(provider.isError, isFalse);
      expect(provider.currentUser, isNull);
      expect(provider.currentUserId, isEmpty);
      expect(provider.errorMessage, isNull);
    });

    test('State awal saat user sudah login harus authenticated', () {
      final mockRepo = MockAuthRepository(mockUser: dummyUser);
      final provider = AuthProvider(authRepository: mockRepo);

      expect(provider.status, equals(AuthStatus.authenticated));
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser, equals(dummyUser));
      expect(provider.currentUserId, equals('owner-uuid-4321'));
      expect(provider.errorMessage, isNull);
    });

    test('login berhasil memperbarui state menjadi authenticated', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onLogin: (email, password) async {
          return AuthResponse(user: dummyUser);
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final statusHistory = <AuthStatus>[];
      provider.addListener(() {
        statusHistory.add(provider.status);
      });

      final result = await provider.login('owner@kosfinder.com', 'password123');

      expect(result, isTrue);
      expect(provider.status, equals(AuthStatus.authenticated));
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser, equals(dummyUser));
      expect(provider.errorMessage, isNull);
      expect(statusHistory, contains(AuthStatus.loading));
      expect(statusHistory.last, equals(AuthStatus.authenticated));
    });

    test('login gagal dengan AuthRepositoryException mencatat pesan error ramah', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onLogin: (email, password) async {
          throw const AuthRepositoryException('Email atau kata sandi tidak valid.');
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final result = await provider.login('owner@kosfinder.com', 'salah');

      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.isError, isTrue);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.errorMessage, equals('Email atau kata sandi tidak valid.'));
    });

    test('login gagal karena error umum memberikan pesan ramah fallback', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onLogin: (email, password) async {
          throw Exception('Koneksi terputus tiba-tiba');
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final result = await provider.login('owner@kosfinder.com', 'pass');

      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.errorMessage, contains('Terjadi kesalahan saat masuk'));
    });

    test('register berhasil memperbarui state menjadi authenticated', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onRegister: (email, password) async {
          return AuthResponse(user: dummyUser);
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final result = await provider.register('newowner@kosfinder.com', 'pass123');

      expect(result, isTrue);
      expect(provider.status, equals(AuthStatus.authenticated));
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser, equals(dummyUser));
      expect(provider.errorMessage, isNull);
    });

    test('register gagal mencatat pesan error spesifik', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onRegister: (email, password) async {
          throw const AuthRepositoryException('Email sudah terdaftar. Silakan masuk.');
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final result = await provider.register('owner@kosfinder.com', 'pass123');

      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.errorMessage, equals('Email sudah terdaftar. Silakan masuk.'));
    });

    test('logout berhasil mengembalikan state ke unauthenticated', () async {
      final mockRepo = MockAuthRepository(
        mockUser: dummyUser,
        onLogout: () async {},
      );
      final provider = AuthProvider(authRepository: mockRepo);
      expect(provider.isAuthenticated, isTrue);

      final result = await provider.logout();

      expect(result, isTrue);
      expect(provider.status, equals(AuthStatus.unauthenticated));
      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentUser, isNull);
      expect(provider.errorMessage, isNull);
    });

    test('logout gagal mencatat status error', () async {
      final mockRepo = MockAuthRepository(
        mockUser: dummyUser,
        onLogout: () async {
          throw const AuthRepositoryException('Gagal logout.');
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      final result = await provider.logout();

      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.errorMessage, equals('Gagal logout.'));
    });

    test('clearError membersihkan errorMessage dan mengembalikan status ke kondisi sebelumnya', () async {
      final mockRepo = MockAuthRepository(
        mockUser: null,
        onLogin: (email, password) async {
          throw const AuthRepositoryException('Gagal masuk');
        },
      );
      final provider = AuthProvider(authRepository: mockRepo);

      await provider.login('a@b.com', 'pass');
      expect(provider.isError, isTrue);
      expect(provider.errorMessage, isNotNull);

      provider.clearError();
      expect(provider.isError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.status, equals(AuthStatus.unauthenticated));
    });

    test('stream authStateChanges otomatis memperbarui currentUser dan status', () async {
      final controller = StreamController<AuthState>.broadcast();
      final mockRepo = MockAuthRepository(
        mockUser: null,
        authStateController: controller,
      );
      final provider = AuthProvider(authRepository: mockRepo);
      expect(provider.isAuthenticated, isFalse);

      final session = Session(
        accessToken: 'token-abc',
        tokenType: 'bearer',
        user: dummyUser,
      );

      controller.add(AuthState(AuthChangeEvent.signedIn, session));
      await pumpEventQueue();

      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser, equals(dummyUser));

      await controller.close();
      provider.dispose();
    });
  });
}
