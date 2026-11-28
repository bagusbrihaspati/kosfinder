import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/auth_provider.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';
import 'package:kosfinder/presentation/screens/owner_kos_list_screen.dart';
import 'package:kosfinder/presentation/widgets/kos_card.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRepositoryForOwnerScreen extends AuthRepository {
  User? mockUser;
  bool logoutCalled = false;

  MockAuthRepositoryForOwnerScreen({this.mockUser});

  @override
  User? getCurrentUser() => mockUser;

  @override
  User? get currentUser => mockUser;

  @override
  Stream<AuthState> get authStateChanges => const Stream<AuthState>.empty();

  @override
  Future<void> logout() async {
    logoutCalled = true;
    mockUser = null;
  }
}

class MockKosRepositoryForOwnerScreen extends KosRepository {
  final Future<List<Kos>> Function(String ownerId)? onGetKosByOwnerId;

  MockKosRepositoryForOwnerScreen({this.onGetKosByOwnerId});

  @override
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    if (onGetKosByOwnerId != null) {
      return onGetKosByOwnerId!(ownerId);
    }
    return [];
  }
}

void main() {
  const testOwner = User(
    id: 'owner-uuid-5555',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00.000Z',
    email: 'juragan@kosfinder.com',
  );

  final sampleOwnerKos = [
    const Kos(
      id: 'k01',
      ownerId: 'owner-uuid-5555',
      name: 'Kos Putri Melati 1',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 3,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 10',
      contactNumber: '081234567890',
    ),
    const Kos(
      id: 'k02',
      ownerId: 'owner-uuid-5555',
      name: 'Kos Putri Melati 2',
      type: 'putri',
      pricePerMonth: 1750000,
      availableRooms: 0,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 12',
      contactNumber: '081234567890',
    ),
  ];

  Widget buildTestableScreen({
    required AuthProvider authProvider,
    required OwnerKosProvider ownerKosProvider,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<OwnerKosProvider>.value(value: ownerKosProvider),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: '/owner-kos',
        routes: {
          '/owner-kos': (context) => OwnerKosListScreen(
                authProvider: authProvider,
                ownerKosProvider: ownerKosProvider,
              ),
          '/': (context) => const Scaffold(
                body: Center(child: Text('Halaman Katalog Publik')),
              ),
        },
      ),
    );
  }

  group('T16: OwnerKosListScreen Widget Tests', () {
    testWidgets('menampilkan daftar kos milik pemilik saat data berhasil dimuat',
        (tester) async {
      final authRepo = MockAuthRepositoryForOwnerScreen(mockUser: testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);

      final kosRepo = MockKosRepositoryForOwnerScreen(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Kos Saya'), findsOneWidget);
      expect(find.byType(KosCard), findsNWidgets(2));
      expect(find.text('Kos Putri Melati 1'), findsOneWidget);
      expect(find.text('Kos Putri Melati 2'), findsOneWidget);
      expect(find.byKey(const Key('add_kos_fab')), findsOneWidget);
      expect(find.byKey(const Key('owner_logout_button')), findsOneWidget);
    });

    testWidgets('menampilkan state kosong jika pemilik belum memiliki properti kos',
        (tester) async {
      final authRepo = MockAuthRepositoryForOwnerScreen(mockUser: testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);

      final kosRepo = MockKosRepositoryForOwnerScreen(
        onGetKosByOwnerId: (ownerId) async => [],
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('owner_kos_empty_state')), findsOneWidget);
      expect(find.text('Belum ada kos yang didaftarkan'), findsOneWidget);
      expect(find.byType(KosCard), findsNothing);
    });

    testWidgets('menampilkan error view dan tombol Coba Lagi saat gagal mengambil data',
        (tester) async {
      final authRepo = MockAuthRepositoryForOwnerScreen(mockUser: testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);

      final kosRepo = MockKosRepositoryForOwnerScreen(
        onGetKosByOwnerId: (ownerId) async {
          throw const KosRepositoryException('Koneksi terputus');
        },
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Terjadi Kesalahan'), findsOneWidget);
      expect(find.text('Koneksi terputus'), findsOneWidget);
      expect(find.byKey(const Key('owner_kos_retry_button')), findsOneWidget);
    });

    testWidgets('tombol logout di AppBar memanggil logout dan kembali ke katalog publik',
        (tester) async {
      final authRepo = MockAuthRepositoryForOwnerScreen(mockUser: testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);

      final kosRepo = MockKosRepositoryForOwnerScreen(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      final logoutButton = find.byKey(const Key('owner_logout_button'));
      expect(logoutButton, findsOneWidget);

      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      expect(authRepo.logoutCalled, isTrue);
      expect(find.text('Halaman Katalog Publik'), findsOneWidget);
      expect(find.byType(OwnerKosListScreen), findsNothing);
    });
  });
}
