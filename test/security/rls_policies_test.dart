import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/owner_kos_provider.dart';

/// Simulator penegakan Row Level Security (RLS) PostgreSQL Supabase sesuai `001_init.sql`.
class MockSupabaseRlsDatabase {
  final Map<String, Kos> _table = {};
  String? _authenticatedUserId;

  /// Mengatur sesi user saat ini (null = anonymous/guest, string = authenticated user UUID).
  void setAuthUser(String? userId) {
    _authenticatedUserId = userId;
  }

  void seed(List<Kos> initialData) {
    for (final item in initialData) {
      _table[item.id] = item;
    }
  }

  Kos? getById(String id) => _table[id];

  /// Kebijakan 1: Akses baca publik (semua pengguna dan tamu dapat melihat katalog kos)
  /// `FOR SELECT USING (true)`
  List<Kos> select() {
    return _table.values.toList();
  }

  /// Kebijakan 2: Pemilik terautentikasi dapat menambahkan data kos baru miliknya
  /// `FOR INSERT TO authenticated WITH CHECK (auth.uid() = owner_id)`
  Kos insert(Kos kos) {
    if (_authenticatedUserId == null) {
      throw const KosRepositoryException(
        'Penolakan RLS: Pengguna anonim/tamu tidak memiliki hak akses menambah data kos.',
      );
    }
    if (kos.ownerId != _authenticatedUserId) {
      throw const KosRepositoryException(
        'Penolakan RLS: owner_id tidak cocok dengan identitas akun yang sedang terautentikasi (auth.uid).',
      );
    }
    final generatedId = kos.id.isEmpty ? 'auto-uuid-${_table.length + 1}' : kos.id;
    final stored = kos.copyWith(id: generatedId);
    _table[generatedId] = stored;
    return stored;
  }

  /// Kebijakan 3: Pemilik hanya dapat memperbarui data kos miliknya sendiri
  /// `FOR UPDATE TO authenticated USING (auth.uid() = owner_id) WITH CHECK (auth.uid() = owner_id)`
  Kos update(Kos kos) {
    if (_authenticatedUserId == null) {
      throw const KosRepositoryException(
        'Penolakan RLS: Pengguna anonim/tamu tidak memiliki hak akses mengubah data kos.',
      );
    }
    final existing = _table[kos.id];
    if (existing == null) {
      throw const KosRepositoryException('Data kos tidak ditemukan.');
    }
    if (existing.ownerId != _authenticatedUserId) {
      throw const KosRepositoryException(
        'Penolakan RLS (USING): Pemilik tidak diizinkan mengubah kos milik pengguna lain.',
      );
    }
    if (kos.ownerId != _authenticatedUserId) {
      throw const KosRepositoryException(
        'Penolakan RLS (WITH CHECK): Tidak diizinkan memindahkan kepemilikan kos ke pengguna lain.',
      );
    }
    _table[kos.id] = kos;
    return kos;
  }

  /// Kebijakan 4: Pemilik hanya dapat menghapus data kos miliknya sendiri secara permanen
  /// `FOR DELETE TO authenticated USING (auth.uid() = owner_id)`
  void delete(String id) {
    if (_authenticatedUserId == null) {
      throw const KosRepositoryException(
        'Penolakan RLS: Pengguna anonim/tamu tidak memiliki hak akses menghapus data kos.',
      );
    }
    final existing = _table[id];
    if (existing == null) {
      throw const KosRepositoryException('Data kos tidak ditemukan.');
    }
    if (existing.ownerId != _authenticatedUserId) {
      throw const KosRepositoryException(
        'Penolakan RLS (USING): Pemilik tidak diizinkan menghapus kos milik pengguna lain.',
      );
    }
    _table.remove(id);
  }
}

/// Repository yang terhubung ke simulator RLS untuk pengujian lapisan integrasi.
class RlsEnforcedKosRepository extends KosRepository {
  final MockSupabaseRlsDatabase db;

  RlsEnforcedKosRepository(this.db);

  @override
  Future<List<Kos>> getAllKos() async => db.select();

  @override
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    return db.select().where((k) => k.ownerId == ownerId).toList();
  }

  @override
  Future<Kos> createKos(Kos kos) async => db.insert(kos);

  @override
  Future<Kos> updateKos(Kos kos) async => db.update(kos);

  @override
  Future<void> deleteKos(String id) async => db.delete(id);
}

void main() {
  const ownerA = 'owner-uuid-aaaa-1111';
  const ownerB = 'owner-uuid-bbbb-2222';

  final kosOwnerA = const Kos(
    id: 'kos-a-01',
    ownerId: ownerA,
    name: 'Kos Melati Owner A',
    type: 'putri',
    pricePerMonth: 1500000,
    availableRooms: 2,
    area: 'Pogung',
    address: 'Jl. Pogung Baru No. 1',
    contactNumber: '081234567890',
  );

  final kosOwnerB = const Kos(
    id: 'kos-b-01',
    ownerId: ownerB,
    name: 'Kos Bintang Owner B',
    type: 'putra',
    pricePerMonth: 1200000,
    availableRooms: 4,
    area: 'Gejayan',
    address: 'Jl. Gejayan No. 20',
    contactNumber: '089876543210',
  );

  group('T21: Suite Pengujian Keamanan Row Level Security (RLS) & Isolasi Kepemilikan', () {
    late MockSupabaseRlsDatabase db;
    late RlsEnforcedKosRepository repository;

    setUp(() {
      db = MockSupabaseRlsDatabase();
      db.seed([kosOwnerA, kosOwnerB]);
      repository = RlsEnforcedKosRepository(db);
    });

    group('Kebijakan 1: Akses Baca Publik (SELECT USING true)', () {
      test('Tamu anonim (belum login) dapat melihat seluruh katalog kos publik', () async {
        db.setAuthUser(null); // Anonim

        final allKos = await repository.getAllKos();

        expect(allKos.length, equals(2));
        expect(allKos.map((k) => k.id), containsAll(['kos-a-01', 'kos-b-01']));
      });

      test('Pengguna terautentikasi dapat membaca katalog kos publik', () async {
        db.setAuthUser(ownerA);

        final allKos = await repository.getAllKos();

        expect(allKos.length, equals(2));
      });
    });

    group('Kebijakan 2: Validasi Penambahan Kos (INSERT WITH CHECK auth.uid() = owner_id)', () {
      test('Tamu anonim ditolak saat mencoba menambahkan data kos', () async {
        db.setAuthUser(null); // Tamu

        const newKos = Kos(
          id: '',
          ownerId: ownerA,
          name: 'Kos Ilegal Tanpa Auth',
          type: 'campur',
          pricePerMonth: 1000000,
          area: 'Sleman',
          address: 'Jl. Kaliurang',
          contactNumber: '081234567890',
        );

        expect(
          () => repository.createKos(newKos),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Pengguna anonim/tamu tidak memiliki hak akses'),
            ),
          ),
        );
      });

      test('Pemilik login berhasil menambahkan kos dengan owner_id miliknya sendiri', () async {
        db.setAuthUser(ownerA);

        final newKos = Kos(
          id: '',
          ownerId: ownerA,
          name: 'Kos Baru Milik Owner A',
          type: 'putri',
          pricePerMonth: 1600000,
          area: 'Pogung',
          address: 'Jl. Pogung No. 99',
          contactNumber: '081234567890',
        );

        final created = await repository.createKos(newKos);

        expect(created.ownerId, equals(ownerA));
        expect(created.name, equals('Kos Baru Milik Owner A'));
        expect(db.getById(created.id), isNotNull);
      });

      test('Pemilik ditolak saat mencoba menyisipkan kos dengan owner_id milik akun lain (spoofing)', () async {
        db.setAuthUser(ownerA);

        // Owner A mencoba menambahkan kos mengatasnamakan Owner B
        final spoofedKos = Kos(
          id: '',
          ownerId: ownerB,
          name: 'Kos Spoofing ID',
          type: 'putra',
          pricePerMonth: 1000000,
          area: 'Gejayan',
          address: 'Jl. Gejayan No. 99',
          contactNumber: '081234567890',
        );

        expect(
          () => repository.createKos(spoofedKos),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('owner_id tidak cocok dengan identitas akun yang sedang terautentikasi'),
            ),
          ),
        );
      });
    });

    group('Kebijakan 3: Isolasi Pengubahan Kos (UPDATE USING & WITH CHECK auth.uid() = owner_id)', () {
      test('Tamu anonim ditolak saat mencoba memperbarui kos apapun', () async {
        db.setAuthUser(null);

        expect(
          () => repository.updateKos(kosOwnerA.copyWith(name: 'Diubah Anonim')),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Pengguna anonim/tamu tidak memiliki hak akses'),
            ),
          ),
        );
      });

      test('Pemilik A berhasil memperbarui kos miliknya sendiri (US06-AC1)', () async {
        db.setAuthUser(ownerA);

        final updated = await repository.updateKos(
          kosOwnerA.copyWith(name: 'Kos Melati Owner A Renovasi', availableRooms: 0),
        );

        expect(updated.name, equals('Kos Melati Owner A Renovasi'));
        expect(updated.availableRooms, equals(0));
        expect(updated.isFull, isTrue);
        expect(db.getById('kos-a-01')?.name, equals('Kos Melati Owner A Renovasi'));
      });

      test('Pemilik A DITOLAK saat mencoba mengubah data kos milik Pemilik B (US06-AC2)', () async {
        db.setAuthUser(ownerA); // Login sebagai Pemilik A

        // Mencoba memanipulasi kos milik Pemilik B
        final tamperedKosB = kosOwnerB.copyWith(
          name: 'Kos B Telah Dibajak Owner A',
          pricePerMonth: 100000,
        );

        expect(
          () => repository.updateKos(tamperedKosB),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('tidak diizinkan mengubah kos milik pengguna lain'),
            ),
          ),
        );

        // Pastikan data kos Pemilik B tetap utuh tidak berubah di database
        final originalB = db.getById('kos-b-01');
        expect(originalB?.name, equals('Kos Bintang Owner B'));
        expect(originalB?.pricePerMonth, equals(1200000));
      });

      test('Pemilik A ditolak saat mencoba mentransfer kepemilikan kos miliknya ke user lain', () async {
        db.setAuthUser(ownerA);

        // Mencoba mengganti ownerId menjadi ownerB
        final transferAttempt = kosOwnerA.copyWith(ownerId: ownerB);

        expect(
          () => repository.updateKos(transferAttempt),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Tidak diizinkan memindahkan kepemilikan kos'),
            ),
          ),
        );
      });
    });

    group('Kebijakan 4: Isolasi Penghapusan Kos (DELETE USING auth.uid() = owner_id)', () {
      test('Tamu anonim ditolak saat mencoba menghapus kos', () async {
        db.setAuthUser(null);

        expect(
          () => repository.deleteKos('kos-a-01'),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Pengguna anonim/tamu tidak memiliki hak akses'),
            ),
          ),
        );
        expect(db.getById('kos-a-01'), isNotNull);
      });

      test('Pemilik A berhasil menghapus kos miliknya sendiri secara permanen (US07-AC1)', () async {
        db.setAuthUser(ownerA);

        await repository.deleteKos('kos-a-01');

        expect(db.getById('kos-a-01'), isNull);
        expect(db.getById('kos-b-01'), isNotNull);
      });

      test('Pemilik A DITOLAK saat mencoba menghapus kos milik Pemilik B (US07-AC2)', () async {
        db.setAuthUser(ownerA); // Login sebagai Pemilik A

        expect(
          () => repository.deleteKos('kos-b-01'), // Target kos milik Pemilik B
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('tidak diizinkan menghapus kos milik pengguna lain'),
            ),
          ),
        );

        // Pastikan kos milik Pemilik B tidak terhapus
        expect(db.getById('kos-b-01'), isNotNull);
        expect(db.getById('kos-b-01')?.name, equals('Kos Bintang Owner B'));
      });
    });

    group('Integrasi OwnerKosProvider dengan Penegakan RLS', () {
      test('OwnerKosProvider memuat hanya kos dengan owner_id yang sesuai', () async {
        db.setAuthUser(ownerA);
        final provider = OwnerKosProvider(repository: repository);

        await provider.fetchOwnerKos(ownerA);

        expect(provider.kosList.length, equals(1));
        expect(provider.kosList.first.id, equals('kos-a-01'));
      });

      test('OwnerKosProvider gagal menghapus kos milik orang lain dan mencatat error RLS', () async {
        db.setAuthUser(ownerA);
        final provider = OwnerKosProvider(repository: repository);
        await provider.fetchOwnerKos(ownerA);

        // Mencoba menghapus kos-b-01
        final success = await provider.deleteKos('kos-b-01');

        expect(success, isFalse);
        expect(provider.errorMessage, contains('tidak diizinkan menghapus kos milik pengguna lain'));
        expect(db.getById('kos-b-01'), isNotNull);
      });
    });
  });
}
