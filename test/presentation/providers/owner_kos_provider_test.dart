import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';

class MockKosRepositoryForOwner extends KosRepository {
  Future<List<Kos>> Function(String ownerId)? onGetKosByOwnerId;
  int getKosByOwnerIdCalls = 0;

  MockKosRepositoryForOwner({this.onGetKosByOwnerId});

  @override
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    getKosByOwnerIdCalls++;
    if (onGetKosByOwnerId != null) {
      return onGetKosByOwnerId!(ownerId);
    }
    return [];
  }
}

void main() {
  final sampleOwnerKos = [
    const Kos(
      id: 'k01',
      ownerId: 'owner-123',
      name: 'Kos Melati Pogung',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 2,
      area: 'Pogung',
      address: 'Jl. Pogung Baru No. 10',
      contactNumber: '081234567890',
    ),
    const Kos(
      id: 'k02',
      ownerId: 'owner-123',
      name: 'Kos Melati 2',
      type: 'putri',
      pricePerMonth: 1600000,
      availableRooms: 0,
      area: 'Pogung',
      address: 'Jl. Pogung Baru No. 12',
      contactNumber: '081234567890',
    ),
  ];

  group('T15 & T16: OwnerKosProvider Unit Tests', () {
    test('State awal provider harus berstatus initial', () {
      final repo = MockKosRepositoryForOwner();
      final provider = OwnerKosProvider(repository: repo);

      expect(provider.status, equals(OwnerKosStatus.initial));
      expect(provider.isInitial, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isLoaded, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.isError, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
    });

    test('fetchOwnerKos berhasil memuat daftar kos milik owner', () async {
      final repo = MockKosRepositoryForOwner(
        onGetKosByOwnerId: (ownerId) async => sampleOwnerKos,
      );
      final provider = OwnerKosProvider(repository: repo);

      await provider.fetchOwnerKos('owner-123');

      expect(provider.status, equals(OwnerKosStatus.loaded));
      expect(provider.isLoaded, isTrue);
      expect(provider.kosList.length, equals(2));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung'));
      expect(provider.errorMessage, isNull);
      expect(repo.getKosByOwnerIdCalls, equals(1));
    });

    test('fetchOwnerKos menghasilkan status empty saat owner belum memiliki kos', () async {
      final repo = MockKosRepositoryForOwner(
        onGetKosByOwnerId: (ownerId) async => [],
      );
      final provider = OwnerKosProvider(repository: repo);

      await provider.fetchOwnerKos('owner-baru');

      expect(provider.status, equals(OwnerKosStatus.empty));
      expect(provider.isEmpty, isTrue);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
    });

    test('fetchOwnerKos dengan ownerId kosong langsung menghasilkan empty tanpa memanggil repository', () async {
      final repo = MockKosRepositoryForOwner();
      final provider = OwnerKosProvider(repository: repo);

      await provider.fetchOwnerKos('');

      expect(provider.status, equals(OwnerKosStatus.empty));
      expect(repo.getKosByOwnerIdCalls, equals(0));
    });

    test('fetchOwnerKos gagal melempar error dan mencatat pesan kesalahan', () async {
      final repo = MockKosRepositoryForOwner(
        onGetKosByOwnerId: (ownerId) async {
          throw const KosRepositoryException('Gagal memuat data dari database.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      await provider.fetchOwnerKos('owner-123');

      expect(provider.status, equals(OwnerKosStatus.error));
      expect(provider.isError, isTrue);
      expect(provider.errorMessage, equals('Gagal memuat data dari database.'));
      expect(provider.kosList, isEmpty);
    });
  });
}
