import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';
import 'package:kosfinder/presentation/screens/kos_form_screen.dart';

class MockKosRepositoryForEditForm extends KosRepository {
  Future<Kos> Function(Kos kos)? onUpdateKos;
  int updateKosCalls = 0;
  Kos? lastUpdatedKos;

  MockKosRepositoryForEditForm({this.onUpdateKos});

  @override
  Future<Kos> updateKos(Kos kos) async {
    updateKosCalls++;
    lastUpdatedKos = kos;
    if (onUpdateKos != null) {
      return onUpdateKos!(kos);
    }
    return kos;
  }
}

void main() {
  const existingKos = Kos(
    id: 'k01-edit-id',
    ownerId: 'owner-uuid-777',
    name: 'Kos Putri Melati Asri',
    type: 'putri',
    pricePerMonth: 1750000,
    availableRooms: 3,
    area: 'Pogung Kidul',
    address: 'Jl. Pogung Kidul No. 18',
    description: 'Kos putri tenang dan asri',
    contactNumber: '081234567890',
    facilityWifi: true,
    facilityAc: true,
    facilityInsideBathroom: true,
    facilityBed: true,
    facilityMotorcycleParking: false,
  );

  Widget buildTestableScreen({
    required OwnerKosProvider ownerKosProvider,
    Kos? kos = existingKos,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: KosFormScreen(
        kos: kos,
        ownerKosProvider: ownerKosProvider,
      ),
    );
  }

  group('T19: KosFormScreen Edit Mode Widget Tests', () {
    testWidgets('menampilkan judul Ubah Kos, data pre-fill terisi lengkap, dan tombol Simpan Perubahan', (tester) async {
      final repo = MockKosRepositoryForEditForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Ubah Kos'), findsOneWidget);
      expect(find.byKey(const Key('save_kos_button')), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsOneWidget);

      // Verifikasi pre-fill
      expect(find.text('Kos Putri Melati Asri'), findsOneWidget);
      expect(find.text('1750000'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Pogung Kidul'), findsOneWidget);
      expect(find.text('Jl. Pogung Kidul No. 18'), findsOneWidget);
      expect(find.text('Kos putri tenang dan asri'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);

      // Verifikasi status checkbox awal
      final wifiTile = tester.widget<CheckboxListTile>(find.byKey(const Key('kos_form_facility_wifi')));
      expect(wifiTile.value, isTrue);

      final parkingTile = tester.widget<CheckboxListTile>(find.byKey(const Key('kos_form_facility_motorcycle_parking')));
      expect(parkingTile.value, isFalse);
    });

    testWidgets('mengubah ketersediaan kamar menjadi 0 (US06-AC1) berhasil memanggil updateKos dengan status penuh', (tester) async {
      final repo = MockKosRepositoryForEditForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      // Ubah ketersediaan kamar menjadi 0
      await tester.enterText(find.byKey(const Key('kos_form_rooms_field')), '0');

      // Ubah nama kos
      await tester.enterText(find.byKey(const Key('kos_form_name_field')), 'Kos Putri Melati Asri Penuh');

      // Simpan perubahan
      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pump();

      expect(repo.updateKosCalls, equals(1));
      expect(repo.lastUpdatedKos, isNotNull);
      expect(repo.lastUpdatedKos!.id, equals('k01-edit-id'));
      expect(repo.lastUpdatedKos!.name, equals('Kos Putri Melati Asri Penuh'));
      expect(repo.lastUpdatedKos!.availableRooms, equals(0));
      expect(repo.lastUpdatedKos!.isFull, isTrue);
      expect(find.text('Data kos berhasil diperbarui'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('menampilkan pesan error saat update gagal karena masalah jaringan (US06-AC3)', (tester) async {
      final repo = MockKosRepositoryForEditForm(
        onUpdateKos: (kos) async {
          throw const KosRepositoryException('Gagal memperbarui data karena masalah jaringan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pumpAndSettle();

      expect(find.text('Gagal memperbarui data karena masalah jaringan.'), findsOneWidget);
    });
  });
}
