import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeGoTrueClient extends Fake implements GoTrueClient {
  User? mockUser;
  Stream<AuthState>? mockAuthState;
  Future<AuthResponse> Function({
    required String email,
    required String password,
  })? onSignInWithPassword;
  Future<AuthResponse> Function({
    required String email,
    required String password,
  })? onSignUp;
  Future<void> Function()? onSignOut;

  @override
  User? get currentUser => mockUser;

  @override
  Stream<AuthState> get onAuthStateChange =>
      mockAuthState ?? const Stream<AuthState>.empty();

  @override
  Future<AuthResponse> signInWithPassword({
    String? email,
    String? phone,
    required String password,
    Object? data,
    String? captchaToken,
  }) async {
    if (onSignInWithPassword != null) {
      return onSignInWithPassword!(email: email ?? '', password: password);
    }
    return AuthResponse();
  }

  @override
  Future<AuthResponse> signUp({
    String? email,
    String? phone,
    required String password,
    Object? data,
    String? emailRedirectTo,
    Map<String, dynamic>? channelData,
    String? captchaToken,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    if (onSignUp != null) {
      return onSignUp!(email: email ?? '', password: password);
    }
    return AuthResponse();
  }

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.global}) async {
    if (onSignOut != null) {
      return onSignOut!();
    }
  }
}

class MockAuthSupabaseClient extends Fake implements SupabaseClient {
  final GoTrueClient mockAuth;

  MockAuthSupabaseClient(this.mockAuth);

  @override
  GoTrueClient get auth => mockAuth;
}

void main() {
  group('T13: AuthRepository Unit Tests', () {
    const testUser = User(
      id: 'owner-uuid-1234',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00.000Z',
      email: 'owner@kosfinder.com',
    );

    test('getCurrentUser dan currentUser mengembalikan objek user saat login', () {
      final fakeAuth = FakeGoTrueClient()..mockUser = testUser;
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(repo.currentUser, equals(testUser));
      expect(repo.getCurrentUser(), equals(testUser));
    });

    test('currentUser mengembalikan null saat belum login', () {
      final fakeAuth = FakeGoTrueClient()..mockUser = null;
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(repo.currentUser, isNull);
      expect(repo.getCurrentUser(), isNull);
    });

    test('authStateChanges meneruskan stream perubahan state autentikasi', () async {
      final controller = StreamController<AuthState>();
      final fakeAuth = FakeGoTrueClient()..mockAuthState = controller.stream;
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      final events = <AuthState>[];
      final sub = repo.authStateChanges.listen(events.add);

      const state = AuthState(AuthChangeEvent.signedIn, null);
      controller.add(state);
      await pumpEventQueue();

      expect(events, contains(state));
      await sub.cancel();
      await controller.close();
    });

    test('login berhasil mengembalikan AuthResponse', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignInWithPassword = ({required email, required password}) async {
          expect(email, equals('owner@kosfinder.com'));
          expect(password, equals('rahasia123'));
          return AuthResponse(
            user: testUser,
          );
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      final response = await repo.login(
        email: '  owner@kosfinder.com  ',
        password: 'rahasia123',
      );

      expect(response.user, equals(testUser));
    });

    test('alias signIn memanggil login dengan benar', () async {
      bool called = false;
      final fakeAuth = FakeGoTrueClient()
        ..onSignInWithPassword = ({required email, required password}) async {
          called = true;
          return AuthResponse(user: testUser);
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      final response = await repo.signIn('owner@kosfinder.com', 'rahasia123');
      expect(called, isTrue);
      expect(response.user, equals(testUser));
    });

    test('login melempar AuthRepositoryException saat kredensial salah', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignInWithPassword = ({required email, required password}) async {
          throw const AuthException('Invalid login credentials');
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(
        repo.login(email: 'owner@kosfinder.com', password: 'wrong'),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Email atau kata sandi tidak valid'),
          ),
        ),
      );
    });

    test('login melempar AuthRepositoryException saat koneksi gagal (SocketException)', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignInWithPassword = ({required email, required password}) async {
          throw const SocketException('Failed host lookup');
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(
        repo.login(email: 'owner@kosfinder.com', password: 'password123'),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Koneksi gagal. Silakan coba lagi'),
          ),
        ),
      );
    });

    test('register berhasil mengembalikan AuthResponse', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignUp = ({required email, required password}) async {
          expect(email, equals('newowner@kosfinder.com'));
          expect(password, equals('passwordBaru123'));
          return AuthResponse(user: testUser);
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      final response = await repo.register(
        email: 'newowner@kosfinder.com',
        password: 'passwordBaru123',
      );

      expect(response.user, equals(testUser));
    });

    test('alias signUp memanggil register dengan benar', () async {
      bool called = false;
      final fakeAuth = FakeGoTrueClient()
        ..onSignUp = ({required email, required password}) async {
          called = true;
          return AuthResponse(user: testUser);
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      final res = await repo.signUp('newowner@kosfinder.com', 'passwordBaru123');
      expect(called, isTrue);
      expect(res.user, equals(testUser));
    });

    test('register melempar AuthRepositoryException saat email sudah terdaftar', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignUp = ({required email, required password}) async {
          throw const AuthException('User already registered');
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(
        repo.register(email: 'owner@kosfinder.com', password: 'password123'),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Email sudah terdaftar'),
          ),
        ),
      );
    });

    test('register melempar AuthRepositoryException saat koneksi jaringan terputus', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignUp = ({required email, required password}) async {
          throw const SocketException('Connection reset by peer');
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(
        repo.register(email: 'owner@kosfinder.com', password: 'password123'),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Koneksi gagal. Silakan coba lagi'),
          ),
        ),
      );
    });

    test('logout berhasil memanggil signOut', () async {
      bool signOutCalled = false;
      final fakeAuth = FakeGoTrueClient()
        ..onSignOut = () async {
          signOutCalled = true;
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      await repo.logout();
      expect(signOutCalled, isTrue);
    });

    test('alias signOut memanggil logout dengan benar', () async {
      bool signOutCalled = false;
      final fakeAuth = FakeGoTrueClient()
        ..onSignOut = () async {
          signOutCalled = true;
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      await repo.signOut();
      expect(signOutCalled, isTrue);
    });

    test('logout melempar AuthRepositoryException saat terjadi kesalahan jaringan', () async {
      final fakeAuth = FakeGoTrueClient()
        ..onSignOut = () async {
          throw const SocketException('Koneksi terputus');
        };
      final mockClient = MockAuthSupabaseClient(fakeAuth);
      final repo = AuthRepository(client: mockClient);

      expect(
        repo.logout(),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Koneksi gagal. Silakan coba lagi'),
          ),
        ),
      );
    });

    test('AuthRepositoryException mencetak toString dengan benar', () {
      const ex = AuthRepositoryException('Pesan kesalahan');
      expect(ex.toString(), equals('AuthRepositoryException: Pesan kesalahan'));
      expect(ex.message, equals('Pesan kesalahan'));
      expect(ex.originalError, isNull);
    });
  });
}
