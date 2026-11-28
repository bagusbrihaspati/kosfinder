import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';
import 'package:kosfinder/presentation/screens/kos_list_screen.dart';
import 'package:kosfinder/presentation/widgets/kos_card.dart';
import 'package:kosfinder/presentation/widgets/search_bar_widget.dart';

/// Mock implementasi [KosRepository] untuk pengujian pencarian T08.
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
      id: 'k01',
      ownerId: 'owner01',
      name: 'Kos Melati Pogung',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 2,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 10',
      description: 'Kos putri nyaman dekat kampus',
      contactNumber: '081234567890',
      facilityWifi: true,
      facilityAc: true,
      facilityInsideBathroom: true,
      facilityBed: true,
      facilityMotorcycleParking: true,
      createdAt: DateTime.parse('2026-01-01T10:00:00.000Z'),
    ),
    Kos(
      id: 'k02',
      ownerId: 'owner02',
      name: 'Kos Putra Pogung Raya',
      type: 'putra',
      pricePerMonth: 1200000,
      availableRooms: 0,
      area: 'Pogung Kidul',
      address: 'Jl. Kaliurang KM 5',
      description: 'Kos putra strategis',
      contactNumber: '081234567891',
      facilityWifi: true,
      facilityMotorcycleParking: true,
      createdAt: DateTime.parse('2026-01-02T10:00:00.000Z'),
    ),
    Kos(
      id: 'k03',
      ownerId: 'owner03',
      name: 'Wisma Gejayan Indah',
      type: 'campur',
      pricePerMonth: 2000000,
      availableRooms: 4,
      area: 'Gejayan',
      address: 'Jl. Affandi No. 25',
      description: 'Kos campur eksklusif',
      contactNumber: '081234567892',
      facilityWifi: true,
      facilityAc: true,
      facilityInsideBathroom: true,
      createdAt: DateTime.parse('2026-01-03T10:00:00.000Z'),
    ),
  ];

  Widget buildTestableScreen({
    required KosListProvider provider,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: KosListScreen(provider: provider),
    );
  }

  group('T08: Unit Tests - Logika Pencarian KosListProvider', () {
    test('State awal pencarian harus kosong dan kosList mengembalikan seluruh data', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      expect(provider.searchQuery, isEmpty);
      expect(provider.isSearching, isFalse);
      expect(provider.isSearchEmpty, isFalse);
      expect(provider.allKos.length, equals(3));
      expect(provider.kosList.length, equals(3));
    });

    test('Pencocokan case-insensitive pada nama kos (US02-AC1)', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      // Pencarian huruf kecil
      provider.setSearchQuery('melati');
      expect(provider.searchQuery, equals('melati'));
      expect(provider.isSearching, isTrue);
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung'));

      // Pencarian huruf besar (case-insensitive)
      provider.setSearchQuery('MELATI');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung'));

      // Pencarian campuran huruf besar dan kecil
      provider.setSearchQuery('MeLaTi');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung'));
    });

    test('Pencocokan case-insensitive pada area kos (US02-AC1)', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      // Pencarian area "gejayan"
      provider.setSearchQuery('gejayan');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Wisma Gejayan Indah'));
      expect(provider.kosList.first.area, equals('Gejayan'));

      // Pencarian area dengan huruf besar
      provider.setSearchQuery('GEJAYAN');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Wisma Gejayan Indah'));
    });

    test('Pencocokan case-insensitive pada alamat kos (US02-AC1)', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      // Pencarian alamat "kaliurang"
      provider.setSearchQuery('kaliurang');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Putra Pogung Raya'));
      expect(provider.kosList.first.address, equals('Jl. Kaliurang KM 5'));

      // Pencarian alamat "affandi"
      provider.setSearchQuery('AFFANDI');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Wisma Gejayan Indah'));
    });

    test('Pencarian kata kunci umum "pogung" mencocokkan beberapa kos yang sesuai', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setSearchQuery('pogung');
      expect(provider.kosList.length, equals(2));
      expect(provider.kosList.map((k) => k.name).toList(),
          containsAll(['Kos Melati Pogung', 'Kos Putra Pogung Raya']));
    });

    test('Menangani spasi di awal dan akhir kata kunci pencarian (trimmed)', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setSearchQuery('   pogung   ');
      expect(provider.kosList.length, equals(2));
    });

    test('Kata kunci hanya berisi spasi mengembalikan seluruh kos', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setSearchQuery('   ');
      expect(provider.isSearching, isFalse);
      expect(provider.kosList.length, equals(3));
    });

    test('Pencarian tidak ditemukan (US02-AC2): kosList kosong dan isSearchEmpty bernilai true', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setSearchQuery('xyz123tidakada');
      expect(provider.isSearching, isTrue);
      expect(provider.isSearchEmpty, isTrue);
      expect(provider.kosList, isEmpty);
      expect(provider.allKos.length, equals(3));
    });

    test('clearSearch mereset searchQuery dan mengembalikan seluruh kos', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setSearchQuery('melati');
      expect(provider.kosList.length, equals(1));

      provider.clearSearch();
      expect(provider.searchQuery, isEmpty);
      expect(provider.isSearching, isFalse);
      expect(provider.isSearchEmpty, isFalse);
      expect(provider.kosList.length, equals(3));
    });

    test('setSearchQuery dengan nilai sama tidak memicu duplikasi notifikasi listener', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      var notifyCount = 0;
      provider.addListener(() {
        notifyCount++;
      });

      provider.setSearchQuery('pogung');
      expect(notifyCount, equals(1));

      // Memanggil kembali dengan nilai yang persis sama
      provider.setSearchQuery('pogung');
      expect(notifyCount, equals(1));
    });
  });

  group('T08: Widget Tests - SearchBarWidget', () {
    testWidgets('menampilkan kolom pencarian dengan hint text dan ikon pencarian', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: SearchBarWidget(
              hintText: 'Cari kos idaman...',
            ),
          ),
        ),
      );

      expect(find.byType(SearchBarWidget), findsOneWidget);
      expect(find.byKey(const Key('search_bar_text_field')), findsOneWidget);
      expect(find.byKey(const Key('search_icon')), findsOneWidget);
      expect(find.text('Cari kos idaman...'), findsOneWidget);
      expect(find.byKey(const Key('search_clear_button')), findsNothing);
    });

    testWidgets('tombol clear muncul saat teks diinput dan menghapus teks saat ditekan', (tester) async {
      String changedText = '';
      bool clearTapped = false;
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SearchBarWidget(
              controller: controller,
              onChanged: (val) => changedText = val,
              onClear: () => clearTapped = true,
            ),
          ),
        ),
      );

      // Awalnya tombol clear belum ada
      expect(find.byKey(const Key('search_clear_button')), findsNothing);

      // Ketik teks pencarian
      await tester.enterText(find.byKey(const Key('search_bar_text_field')), 'Pogung');
      await tester.pump();

      expect(changedText, equals('Pogung'));
      expect(find.byKey(const Key('search_clear_button')), findsOneWidget);

      // Tekan tombol clear
      await tester.tap(find.byKey(const Key('search_clear_button')));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(changedText, isEmpty);
      expect(clearTapped, isTrue);
      expect(find.byKey(const Key('search_clear_button')), findsNothing);
    });
  });

  group('T08: Widget Tests - KosListScreen Search Integration (US02)', () {
    testWidgets('SearchBarWidget muncul di bagian atas KosListScreen', (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      expect(find.byType(SearchBarWidget), findsOneWidget);
      expect(find.byKey(const Key('search_bar_text_field')), findsOneWidget);
      expect(find.byType(KosCard), findsNWidgets(3));
    });

    testWidgets('US02-AC1: Pencarian case-insensitive berdasarkan nama atau area menampilkan kos yang sesuai',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Pastikan ketiga kos tampil pada awal
      expect(find.text('Kos Melati Pogung'), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.text('Wisma Gejayan Indah'), findsOneWidget);

      // Ketik "pogung" dengan huruf kecil (case-insensitive)
      await tester.enterText(find.byKey(const Key('search_bar_text_field')), 'pogung');
      await tester.pumpAndSettle();

      // Hanya 2 kos yang mengandung kata pogung yang tampil
      expect(find.text('Kos Melati Pogung'), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.text('Wisma Gejayan Indah'), findsNothing);
      expect(find.byType(KosCard), findsNWidgets(2));

      // Verifikasi teks status jumlah properti ditemukan
      expect(find.text('Daftar Kos (2 properti ditemukan)'), findsOneWidget);
    });

    testWidgets('US02-AC1: Pencarian berdasarkan alamat menampilkan kos yang sesuai', (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Cari alamat "kaliurang"
      await tester.enterText(find.byKey(const Key('search_bar_text_field')), 'kaliurang');
      await tester.pumpAndSettle();

      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.text('Kos Melati Pogung'), findsNothing);
      expect(find.text('Wisma Gejayan Indah'), findsNothing);
      expect(find.byType(KosCard), findsOneWidget);
      expect(find.text('Daftar Kos (1 properti ditemukan)'), findsOneWidget);
    });

    testWidgets('Menekan tombol clear pada search bar mereset hasil pencarian ke seluruh data',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Cari spesifik "Gejayan"
      await tester.enterText(find.byKey(const Key('search_bar_text_field')), 'Gejayan');
      await tester.pumpAndSettle();

      expect(find.byType(KosCard), findsOneWidget);
      expect(find.text('Wisma Gejayan Indah'), findsOneWidget);

      // Tekan tombol clear
      await tester.tap(find.byKey(const Key('search_clear_button')));
      await tester.pumpAndSettle();

      // Seluruh 3 data kembali tampil
      expect(find.byType(KosCard), findsNWidgets(3));
      expect(find.text('Kos Melati Pogung'), findsOneWidget);
      expect(find.text('Kos Putra Pogung Raya'), findsOneWidget);
      expect(find.text('Wisma Gejayan Indah'), findsOneWidget);
      expect(find.text('Daftar Kos (3 properti ditemukan)'), findsOneWidget);
    });

    testWidgets('US02-AC2: Kata kunci tidak ditemukan menampilkan pesan status kosong dan tidak ada kartu kos',
        (tester) async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => sampleKosList);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      await tester.pumpWidget(buildTestableScreen(provider: provider));
      await tester.pumpAndSettle();

      // Ketik kata kunci yang tidak ada kecocokannya
      await tester.enterText(find.byKey(const Key('search_bar_text_field')), 'xyz123');
      await tester.pumpAndSettle();

      // Verifikasi pesan empty state sesuai US02-AC2 & TASKS.md
      expect(find.text('Tidak ada kos yang cocok dengan pencarian Anda'), findsOneWidget);
      expect(find.byKey(const Key('search_empty_state_card')), findsOneWidget);
      expect(find.byKey(const Key('reset_search_button')), findsOneWidget);

      // Tidak ada kartu kos apapun yang tampil
      expect(find.byType(KosCard), findsNothing);

      // Tekan tombol Reset Pencarian pada empty state
      await tester.ensureVisible(find.byKey(const Key('reset_search_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reset_search_button')));
      await tester.pumpAndSettle();

      // Data kos kembali ditampilkan
      expect(find.byType(KosCard), findsNWidgets(3));
      expect(find.byKey(const Key('search_empty_state_card')), findsNothing);
    });
  });
}
