import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/auth_provider.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';
import 'package:kosfinder/presentation/screens/auth_screen.dart';
import 'package:kosfinder/presentation/screens/kos_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRepository extends AuthRepository {
  User? mockUser;
  Future<AuthResponse> Function(String email, String password)? onLogin;
  Future<AuthResponse> Function(String email, String password)? onRegister;
  Future<void> Function()? onLogout;

  MockAuthRepository({
    this.mockUser,
    this.onLogin,
    this.onRegister,
    this.onLogout,
  });

  @override
  User? getCurrentUser() => mockUser;

  @override
  User? get currentUser => mockUser;

  @override
  Stream<AuthState> get authStateChanges => const Stream<AuthState>.empty();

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

class MockKosRepository extends KosRepository {
  @override
  Future<List<Kos>> getAllKos() async => [];
}

void main() {
  const dummyUser = User(
    id: 'owner-uuid-9999',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00.000Z',
    email: 'test@kosfinder.com',
  );

  Widget buildTestableAuthScreen({
    required AuthProvider authProvider,
    Map<String, WidgetBuilder>? additionalRoutes,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: '/auth',
        routes: {
          '/auth': (context) => AuthScreen(authProvider: authProvider),
          '/owner-kos': (context) => const Scaffold(
                body: Center(child: Text('Halaman Kelola Kos')),
              ),
          ...?additionalRoutes,
        },
      ),
    );
  }

  group('T15: AuthScreen Widget Tests', () {
    testWidgets('menampilkan komponen formulir login dengan lengkap pada mode awal',
        (tester) async {
      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      expect(find.text('Masuk Pemilik Kos'), findsOneWidget);
      expect(find.byKey(const Key('auth_email_field')), findsOneWidget);
      expect(find.byKey(const Key('auth_password_field')), findsOneWidget);
      expect(find.byKey(const Key('auth_submit_button')), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.byKey(const Key('auth_toggle_mode_button')), findsOneWidget);
      expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    });

    testWidgets('validasi form memunculkan pesan error saat field kosong',
        (tester) async {
      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak boleh kosong'), findsOneWidget);
      expect(find.text('Password tidak boleh kosong'), findsOneWidget);
    });

    testWidgets('validasi format email tidak valid dan panjang password kurang dari 6 karakter',
        (tester) async {
      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('auth_email_field')), 'emailsalah');
      await tester.enterText(
          find.byKey(const Key('auth_password_field')), '12345');

      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(find.text('Password minimal 6 karakter'), findsOneWidget);
    });

    testWidgets('beralih ke mode registrasi dan kembali ke login dengan tombol toggle mode',
        (tester) async {
      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Beralih ke mode register
      await tester.tap(find.byKey(const Key('auth_toggle_mode_button')));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Akun Pemilik'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Sudah punya akun? Masuk'), findsOneWidget);

      // Beralih kembali ke mode login
      await tester.tap(find.byKey(const Key('auth_toggle_mode_button')));
      await tester.pumpAndSettle();

      expect(find.text('Masuk Pemilik Kos'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    });

    testWidgets('mengetuk ikon visibility mengubah obscure password',
        (tester) async {
      final mockRepo = MockAuthRepository();
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final visibilityButton =
          find.byKey(const Key('auth_toggle_password_visibility'));
      expect(visibilityButton, findsOneWidget);

      await tester.tap(visibilityButton);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('login berhasil mengarahkan ke rute /owner-kos', (tester) async {
      final mockRepo = MockAuthRepository(
        onLogin: (email, password) async {
          return AuthResponse(user: dummyUser);
        },
      );
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('auth_email_field')), 'owner@kosfinder.com');
      await tester.enterText(
          find.byKey(const Key('auth_password_field')), 'password123');

      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Kelola Kos'), findsOneWidget);
    });

    testWidgets('login gagal memunculkan pesan error di layar', (tester) async {
      final mockRepo = MockAuthRepository(
        onLogin: (email, password) async {
          throw const AuthRepositoryException(
              'Email atau kata sandi tidak valid.');
        },
      );
      final authProvider = AuthProvider(authRepository: mockRepo);

      await tester.pumpWidget(buildTestableAuthScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('auth_email_field')), 'owner@kosfinder.com');
      await tester.enterText(
          find.byKey(const Key('auth_password_field')), 'salah123');

      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email atau kata sandi tidak valid.'), findsAtLeastNWidgets(1));
    });

    testWidgets('navigasi dari KosListScreen menuju AuthScreen saat belum login',
        (tester) async {
      final mockRepo = MockAuthRepository(mockUser: null);
      final authProvider = AuthProvider(authRepository: mockRepo);
      final kosRepo = MockKosRepository();
      final kosProvider = KosListProvider(repository: kosRepo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ChangeNotifierProvider<KosListProvider>.value(value: kosProvider),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            initialRoute: '/',
            routes: {
              '/': (context) => KosListScreen(provider: kosProvider),
              '/auth': (context) => AuthScreen(authProvider: authProvider),
              '/owner-kos': (context) => const Scaffold(
                    body: Center(child: Text('Halaman Kelola Kos')),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ownerActionButton =
          find.byKey(const Key('owner_auth_action_button'));
      expect(ownerActionButton, findsOneWidget);

      await tester.tap(ownerActionButton);
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text('Masuk Pemilik Kos'), findsOneWidget);
    });

    testWidgets('navigasi dari KosListScreen langsung ke OwnerKosListScreen saat sudah login',
        (tester) async {
      final mockRepo = MockAuthRepository(mockUser: dummyUser);
      final authProvider = AuthProvider(authRepository: mockRepo);
      final kosRepo = MockKosRepository();
      final kosProvider = KosListProvider(repository: kosRepo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ChangeNotifierProvider<KosListProvider>.value(value: kosProvider),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            initialRoute: '/',
            routes: {
              '/': (context) => KosListScreen(provider: kosProvider),
              '/auth': (context) => AuthScreen(authProvider: authProvider),
              '/owner-kos': (context) => const Scaffold(
                    body: Center(child: Text('Halaman Kelola Kos')),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ownerActionButton =
          find.byKey(const Key('owner_auth_action_button'));
      await tester.tap(ownerActionButton);
      await tester.pumpAndSettle();

      expect(find.text('Halaman Kelola Kos'), findsOneWidget);
      expect(find.byType(AuthScreen), findsNothing);
    });
  });
}
