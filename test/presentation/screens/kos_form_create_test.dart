import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';
import 'package:kosfinder/presentation/screens/kos_form_screen.dart';

class MockKosRepositoryForForm extends KosRepository {
  Future<Kos> Function(Kos kos)? onCreateKos;
  int createKosCalls = 0;
  Kos? lastCreatedKos;

  MockKosRepositoryForForm({this.onCreateKos});

  @override
  Future<Kos> createKos(Kos kos) async {
    createKosCalls++;
    lastCreatedKos = kos;
    if (onCreateKos != null) {
      return onCreateKos!(kos);
    }
    return kos.copyWith(id: 'created-id-123');
  }
}

void main() {
  Widget buildTestableScreen({
    required OwnerKosProvider ownerKosProvider,
    String ownerId = 'test-owner-id',
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: KosFormScreen(
        ownerKosProvider: ownerKosProvider,
        ownerId: ownerId,
      ),
    );
  }

  group('T18: KosFormScreen Create Mode Widget Tests', () {
    testWidgets('menampilkan judul Tambah Kos, semua field input, dan tombol Simpan Kos', (tester) async {
      final repo = MockKosRepositoryForForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Kos'), findsOneWidget);
      expect(find.byKey(const Key('kos_form_name_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_type_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_price_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_rooms_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_area_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_address_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_contact_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_description_field')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_facility_wifi')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_facility_ac')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_facility_inside_bathroom')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_facility_bed')), findsOneWidget);
      expect(find.byKey(const Key('kos_form_facility_motorcycle_parking')), findsOneWidget);
      expect(find.byKey(const Key('save_kos_button')), findsOneWidget);
      expect(find.text('Simpan Kos'), findsOneWidget);
    });

    testWidgets('menampilkan pesan validasi ketika field wajib dikosongkan saat tombol simpan ditekan', (tester) async {
      final repo = MockKosRepositoryForForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      // Kosongkan rooms (yang secara default terisi 1)
      await tester.enterText(find.byKey(const Key('kos_form_rooms_field')), '');

      // Tekan tombol simpan
      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pumpAndSettle();

      expect(find.text('Nama kos wajib diisi'), findsOneWidget);
      expect(find.text('Harga sewa wajib diisi'), findsOneWidget);
      expect(find.text('Jumlah kamar wajib diisi'), findsOneWidget);
      expect(find.text('Area kos wajib diisi'), findsOneWidget);
      expect(find.text('Alamat kos wajib diisi'), findsOneWidget);
      expect(find.text('Nomor kontak wajib diisi'), findsOneWidget);
      expect(repo.createKosCalls, equals(0));
    });

    testWidgets('menampilkan pesan error jika harga di luar batas Rp100.000 s.d. Rp50.000.000', (tester) async {
      final repo = MockKosRepositoryForForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('kos_form_name_field')), 'Kos Test');
      await tester.enterText(find.byKey(const Key('kos_form_price_field')), '50000'); // < 100000
      await tester.enterText(find.byKey(const Key('kos_form_area_field')), 'Pogung');
      await tester.enterText(find.byKey(const Key('kos_form_address_field')), 'Jl. Pogung No. 1');
      await tester.enterText(find.byKey(const Key('kos_form_contact_field')), '081234567890');

      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pumpAndSettle();

      expect(find.text('Harga sewa harus antara Rp100.000 s.d. Rp50.000.000'), findsOneWidget);
      expect(repo.createKosCalls, equals(0));
    });

    testWidgets('berhasil menyimpan kos baru dengan input lengkap dan mencentang fasilitas', (tester) async {
      final repo = MockKosRepositoryForForm();
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(
        ownerKosProvider: provider,
        ownerId: 'owner-uuid-999',
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('kos_form_name_field')), 'Kos Graha Asri');
      await tester.enterText(find.byKey(const Key('kos_form_price_field')), '1500000');
      await tester.enterText(find.byKey(const Key('kos_form_rooms_field')), '3');
      await tester.enterText(find.byKey(const Key('kos_form_area_field')), 'Pogung Baru');
      await tester.enterText(find.byKey(const Key('kos_form_address_field')), 'Jl. Pogung Baru No. 25');
      await tester.enterText(find.byKey(const Key('kos_form_contact_field')), '081234567890');
      await tester.enterText(find.byKey(const Key('kos_form_description_field')), 'Dekat fakultas teknik UGM');

      // Centang WiFi dan AC
      await tester.ensureVisible(find.byKey(const Key('kos_form_facility_wifi')));
      await tester.tap(find.byKey(const Key('kos_form_facility_wifi')));
      await tester.ensureVisible(find.byKey(const Key('kos_form_facility_ac')));
      await tester.tap(find.byKey(const Key('kos_form_facility_ac')));
      await tester.pumpAndSettle();

      // Submit
      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pump();

      expect(repo.createKosCalls, equals(1));
      expect(repo.lastCreatedKos, isNotNull);
      expect(repo.lastCreatedKos!.name, equals('Kos Graha Asri'));
      expect(repo.lastCreatedKos!.ownerId, equals('owner-uuid-999'));
      expect(repo.lastCreatedKos!.pricePerMonth, equals(1500000));
      expect(repo.lastCreatedKos!.availableRooms, equals(3));
      expect(repo.lastCreatedKos!.facilityWifi, isTrue);
      expect(repo.lastCreatedKos!.facilityAc, isTrue);
      expect(repo.lastCreatedKos!.facilityInsideBathroom, isFalse);
      expect(find.text('Kos berhasil ditambahkan'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('menampilkan pesan error saat createKos gagal karena masalah jaringan', (tester) async {
      final repo = MockKosRepositoryForForm(
        onCreateKos: (kos) async {
          throw const KosRepositoryException('Gagal menyimpan data karena masalah jaringan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      await tester.pumpWidget(buildTestableScreen(ownerKosProvider: provider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('kos_form_name_field')), 'Kos Offline');
      await tester.enterText(find.byKey(const Key('kos_form_price_field')), '1200000');
      await tester.enterText(find.byKey(const Key('kos_form_rooms_field')), '1');
      await tester.enterText(find.byKey(const Key('kos_form_area_field')), 'Gejayan');
      await tester.enterText(find.byKey(const Key('kos_form_address_field')), 'Jl. Gejayan No. 10');
      await tester.enterText(find.byKey(const Key('kos_form_contact_field')), '081234567890');

      await tester.ensureVisible(find.byKey(const Key('save_kos_button')));
      await tester.tap(find.byKey(const Key('save_kos_button')));
      await tester.pumpAndSettle();

      expect(find.text('Gagal menyimpan data karena masalah jaringan.'), findsOneWidget);
    });
  });
}
