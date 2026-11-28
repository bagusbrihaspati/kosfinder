import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';

class MockKosRepositoryForOwner extends KosRepository {
  Future<List<Kos>> Function(String ownerId)? onGetKosByOwnerId;
  Future<Kos> Function(Kos kos)? onCreateKos;
  Future<Kos> Function(Kos kos)? onUpdateKos;
  Future<void> Function(String id)? onDeleteKos;

  int getKosByOwnerIdCalls = 0;
  int createKosCalls = 0;
  int updateKosCalls = 0;
  int deleteKosCalls = 0;

  MockKosRepositoryForOwner({
    this.onGetKosByOwnerId,
    this.onCreateKos,
    this.onUpdateKos,
    this.onDeleteKos,
  });

  @override
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    getKosByOwnerIdCalls++;
    if (onGetKosByOwnerId != null) {
      return onGetKosByOwnerId!(ownerId);
    }
    return [];
  }

  @override
  Future<Kos> createKos(Kos kos) async {
    createKosCalls++;
    if (onCreateKos != null) {
      return onCreateKos!(kos);
    }
    return kos;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    updateKosCalls++;
    if (onUpdateKos != null) {
      return onUpdateKos!(kos);
    }
    return kos;
  }

  @override
  Future<void> deleteKos(String id) async {
    deleteKosCalls++;
    if (onDeleteKos != null) {
      return onDeleteKos!(id);
    }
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
      expect(provider.isSubmitting, isFalse);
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

  group('T17: OwnerKosProvider Mutation Tests (createKos, updateKos, deleteKos)', () {
    test('createKos berhasil menambahkan item ke kosList dan status loaded', () async {
      final repo = MockKosRepositoryForOwner(
        onCreateKos: (kos) async => kos.copyWith(id: 'k03-new'),
      );
      final provider = OwnerKosProvider(repository: repo);

      const newKos = Kos(
        id: '',
        ownerId: 'owner-123',
        name: 'Kos Baru Melati 3',
        type: 'putri',
        pricePerMonth: 1800000,
        availableRooms: 5,
        area: 'Pogung',
        address: 'Jl. Pogung Baru No. 15',
        contactNumber: '081234567890',
      );

      final success = await provider.createKos(newKos);

      expect(success, isTrue);
      expect(repo.createKosCalls, equals(1));
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.id, equals('k03-new'));
      expect(provider.kosList.first.name, equals('Kos Baru Melati 3'));
      expect(provider.status, equals(OwnerKosStatus.loaded));
      expect(provider.errorMessage, isNull);
    });

    test('createKos gagal mencatat errorMessage dan mengembalikan false', () async {
      final repo = MockKosRepositoryForOwner(
        onCreateKos: (kos) async {
          throw const KosRepositoryException('Gagal menyimpan data karena masalah jaringan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      const newKos = Kos(
        id: '',
        ownerId: 'owner-123',
        name: 'Kos Baru Gagal',
        type: 'putra',
        pricePerMonth: 1000000,
        availableRooms: 1,
        area: 'Gejayan',
        address: 'Jl. Gejayan No. 1',
        contactNumber: '081234567890',
      );

      final success = await provider.createKos(newKos);

      expect(success, isFalse);
      expect(provider.errorMessage, equals('Gagal menyimpan data karena masalah jaringan.'));
    });

    test('updateKos berhasil memperbarui item yang sesuai pada kosList', () async {
      final repo = MockKosRepositoryForOwner(
        onGetKosByOwnerId: (ownerId) async => List.of(sampleOwnerKos),
        onUpdateKos: (kos) async => kos,
      );
      final provider = OwnerKosProvider(repository: repo);
      await provider.fetchOwnerKos('owner-123');

      final updatedKos = sampleOwnerKos.first.copyWith(
        name: 'Kos Melati Pogung Renovasi',
        availableRooms: 0,
      );

      final success = await provider.updateKos(updatedKos);

      expect(success, isTrue);
      expect(repo.updateKosCalls, equals(1));
      expect(provider.kosList.first.name, equals('Kos Melati Pogung Renovasi'));
      expect(provider.kosList.first.availableRooms, equals(0));
      expect(provider.kosList.first.isFull, isTrue);
    });

    test('updateKos gagal mengembalikan false dan mencatat errorMessage', () async {
      final repo = MockKosRepositoryForOwner(
        onUpdateKos: (kos) async {
          throw const KosRepositoryException('Gagal memperbarui data karena masalah jaringan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      final success = await provider.updateKos(sampleOwnerKos.first);

      expect(success, isFalse);
      expect(provider.errorMessage, equals('Gagal memperbarui data karena masalah jaringan.'));
    });

    test('deleteKos berhasil menghapus item dan mengubah status jika list kosong', () async {
      final repo = MockKosRepositoryForOwner(
        onGetKosByOwnerId: (ownerId) async => [sampleOwnerKos.first],
        onDeleteKos: (id) async {},
      );
      final provider = OwnerKosProvider(repository: repo);
      await provider.fetchOwnerKos('owner-123');
      expect(provider.kosList.length, equals(1));

      final success = await provider.deleteKos('k01');

      expect(success, isTrue);
      expect(repo.deleteKosCalls, equals(1));
      expect(provider.kosList, isEmpty);
      expect(provider.status, equals(OwnerKosStatus.empty));
      expect(provider.isEmpty, isTrue);
    });

    test('deleteKos gagal mengembalikan false dan mencatat errorMessage', () async {
      final repo = MockKosRepositoryForOwner(
        onDeleteKos: (id) async {
          throw const KosRepositoryException('Gagal menghapus data karena masalah jaringan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);

      final success = await provider.deleteKos('k01');

      expect(success, isFalse);
      expect(provider.errorMessage, equals('Gagal menghapus data karena masalah jaringan.'));
    });

    test('clearError membersihkan errorMessage yang ada', () async {
      final repo = MockKosRepositoryForOwner(
        onDeleteKos: (id) async {
          throw const KosRepositoryException('Terjadi kesalahan.');
        },
      );
      final provider = OwnerKosProvider(repository: repo);
      await provider.deleteKos('k01');
      expect(provider.errorMessage, isNotNull);

      provider.clearError();
      expect(provider.errorMessage, isNull);
    });
  });
}
