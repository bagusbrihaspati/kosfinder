import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';

/// Mock implementasi [KosRepository] untuk pengujian unit [KosListProvider].
class MockKosRepository extends KosRepository {
  Future<List<Kos>> Function()? onGetAllKos;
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
    ),
    Kos(
      id: 'k02',
      ownerId: 'owner02',
      name: 'Kos Putra Pogung Raya',
      type: 'putra',
      pricePerMonth: 1200000,
      availableRooms: 0,
      area: 'Pogung Raya',
      address: 'Jl. Kaliurang KM 5',
      contactNumber: '081234567891',
      createdAt: DateTime.parse('2026-01-03T10:00:00.000Z'),
    ),
  ];

  group('T07: KosListProvider Unit Tests', () {
    test('State awal provider harus berada pada kondisi initial', () {
      final mockRepo = MockKosRepository();
      final provider = KosListProvider(repository: mockRepo);

      expect(provider.status, equals(KosListStatus.initial));
      expect(provider.isInitial, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isLoaded, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.isError, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(mockRepo.getAllKosCalls, equals(0));
    });

    test('Skenario sukses load-all: mengubah state menjadi loaded dan menyimpan data kos', () async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => sampleKosList,
      );
      final provider = KosListProvider(repository: mockRepo);

      final statusHistory = <KosListStatus>[];
      provider.addListener(() {
        statusHistory.add(provider.status);
      });

      await provider.fetchAllKos();

      expect(mockRepo.getAllKosCalls, equals(1));
      expect(provider.status, equals(KosListStatus.loaded));
      expect(provider.isLoaded, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isError, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.kosList.length, equals(2));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung'));
      expect(provider.kosList.last.name, equals('Kos Putra Pogung Raya'));
      expect(provider.errorMessage, isNull);

      // Verifikasi transisi status: loading -> loaded
      expect(statusHistory, equals([KosListStatus.loading, KosListStatus.loaded]));
    });

    test('Skenario data kosong: mengubah state menjadi empty saat repository mengembalikan list kosong', () async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => <Kos>[],
      );
      final provider = KosListProvider(repository: mockRepo);

      final statusHistory = <KosListStatus>[];
      provider.addListener(() {
        statusHistory.add(provider.status);
      });

      await provider.fetchAllKos();

      expect(mockRepo.getAllKosCalls, equals(1));
      expect(provider.status, equals(KosListStatus.empty));
      expect(provider.isEmpty, isTrue);
      expect(provider.isLoaded, isFalse);
      expect(provider.isLoading, isFalse);
      expect(provider.isError, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);

      // Verifikasi transisi status: loading -> empty
      expect(statusHistory, equals([KosListStatus.loading, KosListStatus.empty]));
    });

    test('Skenario error koneksi jaringan: menangani KosRepositoryException dan menyimpan pesan error', () async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => throw const KosRepositoryException(
          'Gagal memuat data. Periksa koneksi internet Anda.',
        ),
      );
      final provider = KosListProvider(repository: mockRepo);

      final statusHistory = <KosListStatus>[];
      provider.addListener(() {
        statusHistory.add(provider.status);
      });

      await provider.fetchAllKos();

      expect(mockRepo.getAllKosCalls, equals(1));
      expect(provider.status, equals(KosListStatus.error));
      expect(provider.isError, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isLoaded, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, equals('Gagal memuat data. Periksa koneksi internet Anda.'));

      // Verifikasi transisi status: loading -> error
      expect(statusHistory, equals([KosListStatus.loading, KosListStatus.error]));
    });

    test('Skenario error generic / tak terduga: menampilkan pesan ramah fallback', () async {
      final mockRepo = MockKosRepository(
        onGetAllKos: () async => throw Exception('Fatal crash database'),
      );
      final provider = KosListProvider(repository: mockRepo);

      await provider.fetchAllKos();

      expect(mockRepo.getAllKosCalls, equals(1));
      expect(provider.status, equals(KosListStatus.error));
      expect(provider.isError, isTrue);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, equals('Gagal memuat data. Periksa koneksi internet Anda.'));
    });

    test('Skenario retry setelah error: berhasil memuat data pada panggilan kedua', () async {
      var callCount = 0;
      final mockRepo = MockKosRepository(
        onGetAllKos: () async {
          callCount++;
          if (callCount == 1) {
            throw const KosRepositoryException('Koneksi terputus');
          }
          return sampleKosList;
        },
      );
      final provider = KosListProvider(repository: mockRepo);

      // Panggilan pertama gagal
      await provider.fetchAllKos();
      expect(provider.isError, isTrue);
      expect(provider.errorMessage, equals('Koneksi terputus'));
      expect(mockRepo.getAllKosCalls, equals(1));

      // Panggilan kedua via retry() berhasil
      await provider.retry();
      expect(provider.isLoaded, isTrue);
      expect(provider.isError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.kosList.length, equals(2));
      expect(mockRepo.getAllKosCalls, equals(2));
    });

    test('Skenario retry dari empty state: memperbarui data saat ada kos baru ditambahkan', () async {
      var callCount = 0;
      final mockRepo = MockKosRepository(
        onGetAllKos: () async {
          callCount++;
          if (callCount == 1) {
            return <Kos>[];
          }
          return sampleKosList;
        },
      );
      final provider = KosListProvider(repository: mockRepo);

      // Panggilan pertama menghasilkan empty
      await provider.fetchAllKos();
      expect(provider.isEmpty, isTrue);
      expect(provider.kosList, isEmpty);

      // Retry menghasilkan data kos baru
      await provider.retry();
      expect(provider.isLoaded, isTrue);
      expect(provider.kosList.length, equals(2));
      expect(mockRepo.getAllKosCalls, equals(2));
    });
  });
}
