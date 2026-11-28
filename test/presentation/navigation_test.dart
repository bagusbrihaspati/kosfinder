import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/domain/entities/filter_criteria.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';
import 'package:kosfinder/presentation/screens/kos_detail_screen.dart';
import 'package:kosfinder/presentation/screens/kos_list_screen.dart';
import 'package:kosfinder/presentation/widgets/kos_card.dart';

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
      availableRooms: 2,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 10',
      description: 'Kos putri nyaman dekat kampus UGM.',
      contactNumber: '081234567890',
      facilityWifi: true,
      facilityAc: true,
      facilityInsideBathroom: true,
      facilityBed: true,
      facilityMotorcycleParking: true,
    ),
    Kos(
      id: 'k02',
      ownerId: 'owner02',
      name: 'Kos Putra Pogung Raya',
      type: 'putra',
      pricePerMonth: 1200000,
      availableRooms: 0,
      area: 'Pogung Kidul',
      address: 'Jl. Kaliurang KM 5 Gang Mawar',
      description: 'Kos putra strategis dan tenang.',
      contactNumber: '081234567891',
      facilityWifi: true,
      facilityMotorcycleParking: true,
    ),
  ];

  Widget buildTestableScreen({required KosListProvider provider}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: KosListScreen(provider: provider),
    );
  }

  group('T12: Widget Tests - Navigasi KosCard ke KosDetailScreen & Penanganan Empty Filter', () {
    testWidgets('mengetuk KosCard bernavigasi ke KosDetailScreen dengan objek Kos terpilih',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Memastikan 2 kartu kos tampil di katalog
      expect(find.byType(KosCard), findsNWidgets(2));
      expect(find.text('Kos Putri Melati'), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);

      // Ketuk kartu kos pertama (Kos Putri Melati)
      await tester.tap(find.text('Kos Putri Melati'));
      await tester.pumpAndSettle();

      // Verifikasi layar KosDetailScreen terbuka
      expect(find.byType(KosDetailScreen), findsOneWidget);
      expect(find.text('Detail Kos'), findsOneWidget);

      // Verifikasi data kos yang dikirim ke KosDetailScreen sesuai
      expect(find.byKey(const Key('detail_kos_name')), findsOneWidget);
      expect(find.text('Kos Putri Melati'), findsOneWidget);
      expect(find.text('Jl. Pogung Baru No. 10'), findsOneWidget);
      expect(find.text('Rp1.500.000'), findsOneWidget);
      expect(find.text('2 kamar tersedia'), findsOneWidget);
      expect(find.text('Kos putri nyaman dekat kampus UGM.'), findsOneWidget);

      // Verifikasi tombol back dapat kembali ke KosListScreen
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(KosListScreen), findsOneWidget);
      expect(find.byType(KosDetailScreen), findsNothing);
    });

    testWidgets('mengetuk kartu kos berstatus penuh menampilkan badge Penuh di detail',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Ketuk kartu kos kedua (Kos Putra Pogung Raya - kamar = 0)
      await tester.ensureVisible(find.text('Kos Putra Pogung Raya'));
      await tester.tap(find.text('Kos Putra Pogung Raya'));
      await tester.pumpAndSettle();

      expect(find.byType(KosDetailScreen), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.byKey(const Key('detail_badge_penuh')), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
      expect(find.text('081234567891'), findsOneWidget);
    });

    testWidgets('US03-AC2: Tampilan kosong saat filter tidak menghasilkan data dan tombol reset filter',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Terapkan filter yang tidak ada kecocokannya (Campur)
      provider.setFilterCriteria(const FilterCriteria(type: 'campur'));
      await tester.pumpAndSettle();

      // Tidak ada KosCard yang tampil
      expect(find.byType(KosCard), findsNothing);

      // Tampil card empty state filter dengan teks sesuai US03-AC2
      expect(find.byKey(const Key('filter_empty_state_card')), findsOneWidget);
      expect(find.text('Tidak ada kos yang sesuai filter'), findsOneWidget);
      expect(find.byKey(const Key('reset_filter_empty_button')), findsOneWidget);

      // Tekan tombol Reset Filter pada empty state
      await tester.ensureVisible(find.byKey(const Key('reset_filter_empty_button')));
      await tester.tap(find.byKey(const Key('reset_filter_empty_button')));
      await tester.pumpAndSettle();

      // Seluruh kartu kos kembali ditampilkan
      expect(find.byType(KosCard), findsNWidgets(2));
      expect(find.byKey(const Key('filter_empty_state_card')), findsNothing);
      expect(provider.isFilterActive, isFalse);
    });
  });
}
