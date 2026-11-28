import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/presentation/screens/about_screen.dart';
import 'package:kosfinder/presentation/screens/kos_list_screen.dart';

/// Mock sederhana untuk [KosRepository] pada pengujian widget.
class MockKosRepository extends KosRepository {
  final Future<List<Kos>> Function()? onGetAllKos;
  int getAllKosCalls = 0;

  MockKosRepository({this.onGetAllKos});

  @override
  Future<List<Kos>> getAllKos() async {
    getAllKosCalls++;
    if (onGetAllKos != null) {
      return onGetAllKos!();
    }
    return [];
  }
}

void main() {
  final sampleKosList = [
    Kos(
      id: 'b1c3b2a1-0000-0000-0000-000000000001',
      ownerId: 'a1b2c3d4-1111-2222-3333-444455556666',
      name: 'Kos Melati Pogung',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 2,
      area: 'Pogung',
      address: 'Jl. Pogung Baru No. 10',
      description: 'Kos putri bersih dan nyaman',
      contactNumber: '081234567890',
      facilityWifi: true,
      facilityAc: true,
      facilityInsideBathroom: true,
      facilityBed: true,
      facilityMotorcycleParking: true,
      createdAt: DateTime.parse('2026-01-01T10:00:00.000Z'),
      updatedAt: DateTime.parse('2026-01-02T10:00:00.000Z'),
    ),
    Kos(
      id: 'b1c3b2a1-0000-0000-0000-000000000002',
      ownerId: 'a1b2c3d4-1111-2222-3333-444455556666',
      name: 'Kos Putra Pogung Raya',
      type: 'putra',
      pricePerMonth: 1200000,
      availableRooms: 0,
      area: 'Pogung Raya',
      address: 'Jl. Kaliurang KM 5',
      contactNumber: '081234567891',
      createdAt: DateTime.parse('2026-01-03T10:00:00.000Z'),
      updatedAt: DateTime.parse('2026-01-04T10:00:00.000Z'),
    ),
  ];

  group('T05: Kerangka Navigasi dan Pengujian Koneksi Awal', () {
    testWidgets('KosFinderApp menampilkan judul KosFinder dan aksi About di AppBar',
        (WidgetTester tester) async {
      await tester.pumpWidget(const KosFinderApp());
      await tester.pumpAndSettle();

      expect(find.text('KosFinder'), findsOneWidget);
      expect(find.byKey(const Key('about_screen_action_button')), findsOneWidget);
      expect(find.byType(KosListScreen), findsOneWidget);
    });

    testWidgets('Navigasi dari KosListScreen ke AboutScreen dan kembali berfungsi dengan benar',
        (WidgetTester tester) async {
      await tester.pumpWidget(const KosFinderApp());
      await tester.pumpAndSettle();

      // Tap ikon Tentang Aplikasi di AppBar
      final aboutButton = find.byKey(const Key('about_screen_action_button'));
      expect(aboutButton, findsOneWidget);
      await tester.tap(aboutButton);
      await tester.pumpAndSettle();

      // Verifikasi halaman AboutScreen terbuka
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('Tentang Aplikasi'), findsOneWidget);

      // Verifikasi identitas pengembang wajib sesuai AGENTS.md Bagian 7
      expect(find.text('2415051090'), findsOneWidget);
      expect(find.text('I Ketut Bagus Brihaspati'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);

      // Navigasi kembali ke layar utama
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Verifikasi kembali ke KosListScreen
      expect(find.byType(KosListScreen), findsOneWidget);
      expect(find.text('KosFinder'), findsOneWidget);
    });

    testWidgets('Menampilkan status belum terkonfigurasi saat AppConfig kosong',
        (WidgetTester tester) async {
      await tester.pumpWidget(const KosFinderApp());
      await tester.pumpAndSettle();

      expect(find.text('Supabase Belum Dikonfigurasi'), findsOneWidget);
      expect(find.text('Belum Dikonfigurasi'), findsOneWidget);
      expect(
        find.textContaining('parameter --dart-define=SUPABASE_URL'),
        findsOneWidget,
      );
    });

    testWidgets('Berhasil menguji koneksi dan menampilkan data kos dari repository',
        (WidgetTester tester) async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => sampleKosList,
      );

      await tester.pumpWidget(KosFinderApp(kosRepository: mockRepo));
      await tester.pumpAndSettle();

      // Verifikasi status koneksi berhasil
      expect(find.text('Koneksi Supabase Berhasil'), findsOneWidget);
      expect(
        find.textContaining('2 data kos dari database'),
        findsOneWidget,
      );

      // Verifikasi data kos ditampilkan
      expect(find.text('Kos Melati Pogung'), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.text('Rp1500000'), findsOneWidget);
      expect(find.text('Rp1200000'), findsOneWidget);
      expect(mockRepo.getAllKosCalls, equals(1));
    });

    testWidgets('Menampilkan pesan kesalahan dan tombol Coba Lagi saat fetch gagal',
        (WidgetTester tester) async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async =>
            throw const KosRepositoryException('Gagal memuat data. Periksa koneksi internet Anda.'),
      );

      await tester.pumpWidget(KosFinderApp(kosRepository: mockRepo));
      await tester.pumpAndSettle();

      // Verifikasi status koneksi gagal
      expect(find.text('Koneksi Gagal'), findsOneWidget);
      expect(
        find.textContaining('Gagal memuat data. Periksa koneksi internet Anda.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('retry_connection_button')), findsOneWidget);

      // Coba tekan tombol Coba Lagi
      await tester.tap(find.byKey(const Key('retry_connection_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.getAllKosCalls, equals(2));
    });

    testWidgets('Menampilkan pesan tabel kosong ketika koneksi berhasil namun belum ada data',
        (WidgetTester tester) async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => <Kos>[],
      );

      await tester.pumpWidget(KosFinderApp(kosRepository: mockRepo));
      await tester.pumpAndSettle();

      expect(find.text('Koneksi Supabase Berhasil'), findsOneWidget);
      expect(find.text('Belum ada kos yang terdaftar'), findsOneWidget);
      expect(find.byKey(const Key('retest_connection_button')), findsOneWidget);
    });
  });
}
