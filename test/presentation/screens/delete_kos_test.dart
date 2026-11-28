import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/auth_provider.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';
import 'package:kosfinder/presentation/screens/kos_form_screen.dart';
import 'package:kosfinder/presentation/screens/owner_kos_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRepoForDeleteTest extends AuthRepository {
  final User user;

  MockAuthRepoForDeleteTest(this.user);

  @override
  User? getCurrentUser() => user;

  @override
  User? get currentUser => user;

  @override
  Stream<AuthState> get authStateChanges => const Stream<AuthState>.empty();
}

class MockKosRepoForDeleteTest extends KosRepository {
  final Future<List<Kos>> Function(String ownerId)? onGetKosByOwnerId;
  final Future<void> Function(String id)? onDeleteKos;
  int deleteCalls = 0;
  String? lastDeletedId;

  MockKosRepoForDeleteTest({
    this.onGetKosByOwnerId,
    this.onDeleteKos,
  });

  @override
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    if (onGetKosByOwnerId != null) {
      return onGetKosByOwnerId!(ownerId);
    }
    return [];
  }

  @override
  Future<void> deleteKos(String id) async {
    deleteCalls++;
    lastDeletedId = id;
    if (onDeleteKos != null) {
      return onDeleteKos!(id);
    }
  }
}

void main() {
  const testOwner = User(
    id: 'owner-uuid-1111',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00.000Z',
    email: 'juragan@kosfinder.com',
  );

  final sampleOwnerKos = [
    const Kos(
      id: 'k01',
      ownerId: 'owner-uuid-1111',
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
      ownerId: 'owner-uuid-1111',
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
        home: OwnerKosListScreen(
          authProvider: authProvider,
          ownerKosProvider: ownerKosProvider,
        ),
      ),
    );
  }

  group('T19 & T20: OwnerKosListScreen CRUD Actions & Delete Dialog', () {
    testWidgets('tombol FAB Tambah Kos membuka KosFormScreen dalam mode Tambah', (tester) async {
      final authRepo = MockAuthRepoForDeleteTest(testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);
      final kosRepo = MockKosRepoForDeleteTest(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      final fab = find.byKey(const Key('add_kos_fab'));
      expect(fab, findsOneWidget);

      await tester.tap(fab);
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Tambah Kos'), findsOneWidget);
    });

    testWidgets('tombol Ubah pada item kos membuka KosFormScreen dalam mode Edit', (tester) async {
      final authRepo = MockAuthRepoForDeleteTest(testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);
      final kosRepo = MockKosRepoForDeleteTest(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      final editButton = find.byKey(const Key('edit_kos_button_k01'));
      expect(editButton, findsOneWidget);

      await tester.tap(editButton);
      await tester.pumpAndSettle();

      expect(find.byType(KosFormScreen), findsOneWidget);
      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.text('Kos Putri Melati 1'), findsOneWidget);
    });

    testWidgets('menekan tombol Hapus memunculkan AlertDialog konfirmasi hapus permanen', (tester) async {
      final authRepo = MockAuthRepoForDeleteTest(testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);
      final kosRepo = MockKosRepoForDeleteTest(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      final deleteButton = find.byKey(const Key('delete_kos_button_k01'));
      expect(deleteButton, findsOneWidget);

      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete_confirmation_dialog')), findsOneWidget);
      expect(find.text('Konfirmasi Hapus'), findsOneWidget);
      expect(
        find.textContaining('Apakah Anda yakin ingin menghapus kos "Kos Putri Melati 1" secara permanen?'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('cancel_delete_button')), findsOneWidget);
      expect(find.byKey(const Key('confirm_delete_button')), findsOneWidget);
    });

    testWidgets('menekan Batal pada dialog konfirmasi membatalkan proses penghapusan', (tester) async {
      final authRepo = MockAuthRepoForDeleteTest(testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);
      final kosRepo = MockKosRepoForDeleteTest(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete_kos_button_k01')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('cancel_delete_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete_confirmation_dialog')), findsNothing);
      expect(kosRepo.deleteCalls, equals(0));
    });

    testWidgets('menyetujui konfirmasi Hapus memanggil deleteKos dan memperbarui tampilan', (tester) async {
      final authRepo = MockAuthRepoForDeleteTest(testOwner);
      final authProvider = AuthProvider(authRepository: authRepo);
      final kosRepo = MockKosRepoForDeleteTest(
        onGetKosByOwnerId: (ownerId) async => List.of(sampleOwnerKos),
        onDeleteKos: (id) async {},
      );
      final ownerKosProvider = OwnerKosProvider(repository: kosRepo);

      await tester.pumpWidget(buildTestableScreen(
        authProvider: authProvider,
        ownerKosProvider: ownerKosProvider,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete_kos_button_k01')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_delete_button')));
      await tester.pumpAndSettle();

      expect(kosRepo.deleteCalls, equals(1));
      expect(kosRepo.lastDeletedId, equals('k01'));
      expect(find.text('Kos "Kos Putri Melati 1" berhasil dihapus.'), findsOneWidget);
    });
  });
}
