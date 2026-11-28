import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/domain/entities/filter_criteria.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';
import 'package:kosfinder/presentation/screens/kos_list_screen.dart';
import 'package:kosfinder/presentation/widgets/filter_modal.dart';

class MockKosRepository extends KosRepository {
  final Future<List<Kos>> Function()? onGetAllKos;
  MockKosRepository({this.onGetAllKos});

  @override
  Future<List<Kos>> getAllKos() async {
    if (onGetAllKos != null) return onGetAllKos!();
    return [];
  }
}

void main() {
  final sampleKosList = [
    Kos(
      id: 'k01',
      ownerId: 'owner01',
      name: 'Kos Putri Melati',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 3,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 12',
      contactNumber: '081234567890',
      facilityWifi: true,
      facilityAc: true,
    ),
    Kos(
      id: 'k02',
      ownerId: 'owner02',
      name: 'Kos Putra Barokah',
      type: 'putra',
      pricePerMonth: 900000,
      availableRooms: 2,
      area: 'Pogung Kidul',
      address: 'Jl. Kaliurang KM 5',
      contactNumber: '081234567891',
      facilityWifi: true,
    ),
  ];

  Widget buildTestableModal({
    FilterCriteria initialCriteria = const FilterCriteria(),
    ValueChanged<FilterCriteria>? onApply,
    VoidCallback? onReset,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: FilterModal(
          initialCriteria: initialCriteria,
          onApply: onApply,
          onReset: onReset,
        ),
      ),
    );
  }

  group('T10: Widget Tests - FilterModal', () {
    testWidgets('menampilkan seluruh komponen UI modal filter dengan lengkap',
        (tester) async {
      await tester.pumpWidget(buildTestableModal());

      // Header
      expect(find.text('Filter Kos'), findsOneWidget);
      expect(find.byKey(const Key('filter_modal_close_button')), findsOneWidget);

      // 4 Pilihan Tipe Kos
      expect(find.byKey(const Key('filter_chip_type_semua')), findsOneWidget);
      expect(find.byKey(const Key('filter_chip_type_putra')), findsOneWidget);
      expect(find.byKey(const Key('filter_chip_type_putri')), findsOneWidget);
      expect(find.byKey(const Key('filter_chip_type_campur')), findsOneWidget);

      // Rentang Harga
      expect(find.byKey(const Key('filter_min_price_field')), findsOneWidget);
      expect(find.byKey(const Key('filter_max_price_field')), findsOneWidget);

      // 5 Fasilitas
      expect(find.byKey(const Key('filter_facility_wifi')), findsOneWidget);
      expect(find.byKey(const Key('filter_facility_ac')), findsOneWidget);
      expect(
          find.byKey(const Key('filter_facility_inside_bathroom')), findsOneWidget);
      expect(find.byKey(const Key('filter_facility_bed')), findsOneWidget);
      expect(find.byKey(const Key('filter_facility_motorcycle_parking')),
          findsOneWidget);

      // Tombol Aksi
      expect(find.byKey(const Key('reset_filter_button')), findsOneWidget);
      expect(find.byKey(const Key('apply_filter_button')), findsOneWidget);
    });

    testWidgets(
        'memilih kriteria filter dan mengirimkan objek FilterCriteria saat tombol terapkan ditekan',
        (tester) async {
      FilterCriteria? appliedCriteria;

      await tester.pumpWidget(
        buildTestableModal(
          onApply: (criteria) {
            appliedCriteria = criteria;
          },
        ),
      );

      // Pilih tipe 'putri'
      await tester.tap(find.byKey(const Key('filter_chip_type_putri')));
      await tester.pump();

      // Isi harga minimum dan maksimum
      await tester.enterText(
          find.byKey(const Key('filter_min_price_field')), '500000');
      await tester.enterText(
          find.byKey(const Key('filter_max_price_field')), '1500000');
      await tester.pump();

      // Centang Wi-Fi dan AC
      await tester.tap(find.byKey(const Key('filter_facility_wifi')));
      await tester.tap(find.byKey(const Key('filter_facility_ac')));
      await tester.pump();

      // Tekan tombol Terapkan Filter
      await tester.tap(find.byKey(const Key('apply_filter_button')));
      await tester.pumpAndSettle();

      expect(appliedCriteria, isNotNull);
      expect(appliedCriteria!.type, equals('putri'));
      expect(appliedCriteria!.minPrice, equals(500000));
      expect(appliedCriteria!.maxPrice, equals(1500000));
      expect(appliedCriteria!.facilityWifi, isTrue);
      expect(appliedCriteria!.facilityAc, isTrue);
      expect(appliedCriteria!.facilityInsideBathroom, isFalse);
      expect(appliedCriteria!.facilityBed, isFalse);
      expect(appliedCriteria!.facilityMotorcycleParking, isFalse);
      expect(appliedCriteria!.activeFiltersCount, equals(5));
    });

    testWidgets(
        'membersihkan titik/koma pemisah ribuan pada input harga maksimum dan minimum',
        (tester) async {
      FilterCriteria? appliedCriteria;

      await tester.pumpWidget(
        buildTestableModal(
          onApply: (criteria) {
            appliedCriteria = criteria;
          },
        ),
      );

      // Isi harga dengan pemisah ribuan (titik)
      await tester.enterText(
          find.byKey(const Key('filter_min_price_field')), '500.000');
      await tester.enterText(
          find.byKey(const Key('filter_max_price_field')), '1.500.000');
      await tester.pump();

      // Tekan tombol Terapkan Filter
      await tester.tap(find.byKey(const Key('apply_filter_button')));
      await tester.pumpAndSettle();

      expect(appliedCriteria, isNotNull);
      expect(appliedCriteria!.minPrice, equals(500000));
      expect(appliedCriteria!.maxPrice, equals(1500000));
    });

    testWidgets('tombol reset mereset seluruh isian form modal ke nilai default',
        (tester) async {
      bool resetCalled = false;

      await tester.pumpWidget(
        buildTestableModal(
          initialCriteria: const FilterCriteria(
            type: 'campur',
            minPrice: 1000000,
            maxPrice: 2000000,
            facilityWifi: true,
            facilityAc: true,
          ),
          onReset: () {
            resetCalled = true;
          },
        ),
      );

      // Verifikasi initial criteria terisi
      final minField =
          tester.widget<TextField>(find.byKey(const Key('filter_min_price_field')));
      expect(minField.controller?.text, equals('1000000'));

      // Tekan tombol Reset Filter
      await tester.tap(find.byKey(const Key('reset_filter_button')));
      await tester.pump();

      expect(resetCalled, isTrue);

      // Verifikasi input kosong kembali
      final minFieldAfter =
          tester.widget<TextField>(find.byKey(const Key('filter_min_price_field')));
      expect(minFieldAfter.controller?.text, isEmpty);
      final maxFieldAfter =
          tester.widget<TextField>(find.byKey(const Key('filter_max_price_field')));
      expect(maxFieldAfter.controller?.text, isEmpty);
    });
  });

  group('T10: Widget Tests - KosListScreen Filter Button & Badge Integration', () {
    testWidgets('tombol filter tampil di KosListScreen dengan badge jumlah filter aktif',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: KosListScreen(provider: provider),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol filter ada
      expect(find.byKey(const Key('filter_button')), findsOneWidget);
      expect(find.byKey(const Key('filter_badge')), findsOneWidget);

      // Awalnya activeFiltersCount == 0 sehingga badge tidak menampilkan teks
      final badgeBefore = tester.widget<Badge>(find.byKey(const Key('filter_badge')));
      expect(badgeBefore.isLabelVisible, isFalse);

      // Update provider dengan 3 filter aktif
      provider.setFilterCriteria(
        const FilterCriteria(
          type: 'putri',
          maxPrice: 1500000,
          facilityWifi: true,
        ),
      );
      await tester.pumpAndSettle();

      // Badge menampilkan angka '3'
      final badgeAfter = tester.widget<Badge>(find.byKey(const Key('filter_badge')));
      expect(badgeAfter.isLabelVisible, isTrue);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('menekan tombol filter membuka FilterModal bottom sheet',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: KosListScreen(provider: provider),
        ),
      );
      await tester.pumpAndSettle();

      // Tap tombol filter
      await tester.tap(find.byKey(const Key('filter_button')));
      await tester.pumpAndSettle();

      // Modal bottom sheet terbuka
      expect(find.byType(FilterModal), findsOneWidget);
      expect(find.text('Filter Kos'), findsOneWidget);
    });
  });
}
