import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fake builder untuk menyimulasikan builder transformasi PostgrestMap tunggal.
class FakePostgrestMapTransformBuilder extends Fake
    implements PostgrestTransformBuilder<PostgrestMap> {
  final Future<PostgrestMap> _future;

  FakePostgrestMapTransformBuilder(this._future);

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestMap value) onValue, {
    Function? onError,
  }) {
    return _future.then(onValue, onError: onError);
  }

  @override
  Future<PostgrestMap> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) {
    return _future.catchError(onError, test: test);
  }
}

/// Fake builder untuk menyimulasikan builder rantai pemanggilan Supabase/PostgREST.
class FakePostgrestFilterBuilder extends Fake
    implements PostgrestFilterBuilder<PostgrestList> {
  final Future<dynamic> _future;
  final Map<String, dynamic>? singleResult;

  FakePostgrestFilterBuilder(this._future, {this.singleResult});

  @override
  PostgrestFilterBuilder<PostgrestList> eq(String column, Object value) {
    return this;
  }

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    return FakePostgrestMapTransformBuilder(
      _future.then((res) {
        if (res is PostgrestException) throw res;
        if (res is SocketException) throw res;
        if (res is Exception) throw res;
        if (singleResult != null) return singleResult!;
        if (res is Map<String, dynamic>) return res;
        if (res is List && res.isNotEmpty) return res.first as Map<String, dynamic>;
        return <String, dynamic>{};
      }),
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    return this;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    return _future.then((res) {
      if (res is List) {
        return onValue(res.cast<Map<String, dynamic>>());
      }
      return onValue([]);
    }, onError: onError);
  }

  @override
  Future<PostgrestList> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) {
    return _future
        .then((res) => (res as List).cast<Map<String, dynamic>>())
        .catchError(onError, test: test);
  }

  @override
  Future<PostgrestList> whenComplete(FutureOr<void> Function() action) {
    return _future
        .then((res) => (res as List).cast<Map<String, dynamic>>())
        .whenComplete(action);
  }
}

/// Fake builder untuk menyimulasikan `SupabaseQueryBuilder`.
class FakeSupabaseQueryBuilder extends Fake implements SupabaseQueryBuilder {
  final PostgrestFilterBuilder<PostgrestList> Function([String columns])?
      onSelect;
  final PostgrestFilterBuilder<PostgrestList> Function(Object values)? onInsert;
  final PostgrestFilterBuilder<PostgrestList> Function(Map values)? onUpdate;
  final PostgrestFilterBuilder<PostgrestList> Function()? onDelete;

  FakeSupabaseQueryBuilder({
    this.onSelect,
    this.onInsert,
    this.onUpdate,
    this.onDelete,
  });

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    final handler = onSelect;
    if (handler != null) {
      return handler(columns);
    }
    throw UnimplementedError('select dipanggil tanpa handler.');
  }

  @override
  PostgrestFilterBuilder<PostgrestList> insert(Object values,
      {bool defaultToNull = true}) {
    final handler = onInsert;
    if (handler != null) {
      return handler(values);
    }
    throw UnimplementedError('insert dipanggil tanpa handler.');
  }

  @override
  PostgrestFilterBuilder<PostgrestList> update(Map values,
      {bool defaultToNull = true}) {
    final handler = onUpdate;
    if (handler != null) {
      return handler(values);
    }
    throw UnimplementedError('update dipanggil tanpa handler.');
  }

  @override
  PostgrestFilterBuilder<PostgrestList> delete() {
    final handler = onDelete;
    if (handler != null) {
      return handler();
    }
    throw UnimplementedError('delete dipanggil tanpa handler.');
  }
}

/// Mock client untuk menyimulasikan [SupabaseClient] pada unit test.
class MockSupabaseClient extends Fake implements SupabaseClient {
  final SupabaseQueryBuilder Function(String table)? onFrom;

  MockSupabaseClient({this.onFrom});

  @override
  SupabaseQueryBuilder from(String table) {
    final handler = onFrom;
    if (handler != null) {
      return handler(table);
    }
    throw UnimplementedError('from dipanggil tanpa handler.');
  }
}

void main() {
  group('KosRepository', () {
    final sampleKosMap = <String, dynamic>{
      'id': 'b1c3b2a1-0000-0000-0000-000000000001',
      'owner_id': 'a1b2c3d4-1111-2222-3333-444455556666',
      'name': 'Kos Melati Pogung',
      'type': 'putri',
      'price_per_month': 1500000,
      'available_rooms': 2,
      'area': 'Pogung',
      'address': 'Jl. Pogung Baru No. 10',
      'description': 'Kos putri bersih dan nyaman',
      'contact_number': '081234567890',
      'facility_wifi': true,
      'facility_ac': true,
      'facility_inside_bathroom': true,
      'facility_bed': true,
      'facility_motorcycle_parking': true,
      'created_at': '2026-01-01T10:00:00.000Z',
      'updated_at': '2026-01-02T10:00:00.000Z',
    };

    test('getAllKos berhasil mengembalikan list Kos saat query sukses', () async {
      String? requestedTable;
      String? requestedColumns;

      final mockClient = MockSupabaseClient(
        onFrom: (table) {
          requestedTable = table;
          return FakeSupabaseQueryBuilder(
            onSelect: ([columns = '*']) {
              requestedColumns = columns;
              return FakePostgrestFilterBuilder(
                Future.value([sampleKosMap]),
              );
            },
          );
        },
      );

      final repository = KosRepository(client: mockClient);
      final result = await repository.getAllKos();

      expect(requestedTable, equals('kos'));
      expect(requestedColumns, equals('*'));
      expect(result.length, equals(1));
      expect(result.first, isA<Kos>());
      expect(result.first.id, equals('b1c3b2a1-0000-0000-0000-000000000001'));
      expect(result.first.name, equals('Kos Melati Pogung'));
      expect(result.first.availableRooms, equals(2));
      expect(result.first.isFull, isFalse);
    });

    test('getAllKos mengembalikan list kosong saat database tidak memiliki data', () async {
      final mockClient = MockSupabaseClient(
        onFrom: (table) {
          return FakeSupabaseQueryBuilder(
            onSelect: ([columns = '*']) {
              return FakePostgrestFilterBuilder(
                Future.value([]),
              );
            },
          );
        },
      );

      final repository = KosRepository(client: mockClient);
      final result = await repository.getAllKos();

      expect(result, isEmpty);
    });

    test('getAllKos melempar KosRepositoryException saat terjadi SocketException (jaringan gagal)', () async {
      final mockClient = MockSupabaseClient(
        onFrom: (table) {
          return FakeSupabaseQueryBuilder(
            onSelect: ([columns = '*']) {
              return FakePostgrestFilterBuilder(
                Future.error(
                  const SocketException('Failed host lookup: db.xyz.supabase.co'),
                ),
              );
            },
          );
        },
      );

      final repository = KosRepository(client: mockClient);

      expect(
        repository.getAllKos(),
        throwsA(
          isA<KosRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Periksa koneksi internet Anda'),
          ),
        ),
      );
    });

    test('getAllKos melempar KosRepositoryException saat terjadi PostgrestException', () async {
      final mockClient = MockSupabaseClient(
        onFrom: (table) {
          return FakeSupabaseQueryBuilder(
            onSelect: ([columns = '*']) {
              return FakePostgrestFilterBuilder(
                Future.error(
                  const PostgrestException(
                    message: 'relation "kos" does not exist',
                    code: '42P01',
                  ),
                ),
              );
            },
          );
        },
      );

      final repository = KosRepository(client: mockClient);

      expect(
        repository.getAllKos(),
        throwsA(
          isA<KosRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Gagal memuat data dari database'),
          ),
        ),
      );
    });

    test('getAllKos melempar KosRepositoryException saat terjadi error umum lainnya', () async {
      final mockClient = MockSupabaseClient(
        onFrom: (table) {
          return FakeSupabaseQueryBuilder(
            onSelect: ([columns = '*']) {
              return FakePostgrestFilterBuilder(
                Future.error(Exception('Terjadi kesalahan tak terduga')),
              );
            },
          );
        },
      );

      final repository = KosRepository(client: mockClient);

      expect(
        repository.getAllKos(),
        throwsA(
          isA<KosRepositoryException>().having(
            (e) => e.message,
            'message',
            contains('Periksa koneksi internet Anda'),
          ),
        ),
      );
    });

    test('KosRepositoryException toString dan atribut mencetak pesan dengan benar', () {
      const exception = KosRepositoryException('Koneksi terputus');
      expect(
        exception.toString(),
        equals('KosRepositoryException: Koneksi terputus'),
      );
      expect(exception.message, equals('Koneksi terputus'));
      expect(exception.originalError, isNull);

      final socketError = const SocketException('Network error');
      final exceptionWithCause =
          KosRepositoryException('Koneksi terputus', socketError);
      expect(exceptionWithCause.originalError, equals(socketError));
    });

    test('KosRepository dapat diinisialisasi tanpa parameter client', () {
      final repo = KosRepository();
      expect(repo, isNotNull);
    });

    group('T13: getKosByOwnerId', () {
      const ownerId = 'a1b2c3d4-1111-2222-3333-444455556666';

      test('berhasil mengembalikan list Kos milik owner tertentu', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onSelect: ([columns = '*']) {
                return FakePostgrestFilterBuilder(
                  Future.value([sampleKosMap]),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        final result = await repository.getKosByOwnerId(ownerId);

        expect(result.length, equals(1));
        expect(result.first.ownerId, equals(ownerId));
        expect(result.first.name, equals('Kos Melati Pogung'));
      });

      test('alias getKosByOwner memanggil getKosByOwnerId dengan benar', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onSelect: ([columns = '*']) {
                return FakePostgrestFilterBuilder(
                  Future.value([sampleKosMap]),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        final result = await repository.getKosByOwner(ownerId);

        expect(result.length, equals(1));
        expect(result.first.ownerId, equals(ownerId));
      });

      test('mengembalikan list kosong jika owner belum memiliki kos', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onSelect: ([columns = '*']) {
                return FakePostgrestFilterBuilder(
                  Future.value([]),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        final result = await repository.getKosByOwnerId('owner-tanpa-kos');

        expect(result, isEmpty);
      });

      test('melempar KosRepositoryException jika terjadi SocketException', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onSelect: ([columns = '*']) {
                return FakePostgrestFilterBuilder(
                  Future.error(const SocketException('Tidak ada koneksi')),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.getKosByOwnerId(ownerId),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Periksa koneksi internet Anda'),
            ),
          ),
        );
      });

      test('melempar KosRepositoryException jika terjadi PostgrestException', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onSelect: ([columns = '*']) {
                return FakePostgrestFilterBuilder(
                  Future.error(
                    const PostgrestException(message: 'Query error RLS'),
                  ),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.getKosByOwnerId(ownerId),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Query error RLS'),
            ),
          ),
        );
      });
    });

    group('T17: Mutation CRUD Repository Tests (createKos, updateKos, deleteKos)', () {
      final sampleKos = Kos.fromJson(sampleKosMap);

      test('createKos berhasil menyimpan data dan mengembalikan model Kos tersimpan', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onInsert: (values) {
                return FakePostgrestFilterBuilder(
                  Future.value(sampleKosMap),
                  singleResult: sampleKosMap,
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        final result = await repository.createKos(sampleKos);

        expect(result.id, equals(sampleKos.id));
        expect(result.name, equals('Kos Melati Pogung'));
      });

      test('createKos melempar KosRepositoryException saat terjadi SocketException', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onInsert: (values) {
                return FakePostgrestFilterBuilder(
                  Future.error(const SocketException('Koneksi terputus')),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.createKos(sampleKos),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Gagal menyimpan data karena masalah jaringan'),
            ),
          ),
        );
      });

      test('updateKos berhasil memperbarui data dan mengembalikan model Kos terbarui', () async {
        final updatedMap = Map<String, dynamic>.from(sampleKosMap)
          ..['name'] = 'Kos Melati Pogung Baru';

        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onUpdate: (values) {
                return FakePostgrestFilterBuilder(
                  Future.value(updatedMap),
                  singleResult: updatedMap,
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        final result = await repository.updateKos(sampleKos.copyWith(name: 'Kos Melati Pogung Baru'));

        expect(result.name, equals('Kos Melati Pogung Baru'));
      });

      test('updateKos melempar KosRepositoryException saat terjadi SocketException', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onUpdate: (values) {
                return FakePostgrestFilterBuilder(
                  Future.error(const SocketException('Offline')),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.updateKos(sampleKos),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('Gagal memperbarui data karena masalah jaringan'),
            ),
          ),
        );
      });

      test('deleteKos berhasil menghapus data tanpa error', () async {
        var deleteCalled = false;
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onDelete: () {
                deleteCalled = true;
                return FakePostgrestFilterBuilder(
                  Future.value([sampleKosMap]),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);
        await repository.deleteKos('k01');

        expect(deleteCalled, isTrue);
      });

      test('deleteKos melempar KosRepositoryException jika hasil kembalian kosong (ditolak RLS)', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onDelete: () {
                return FakePostgrestFilterBuilder(
                  Future.value([]),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.deleteKos('k01'),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('RLS'),
            ),
          ),
        );
      });

      test('deleteKos melempar KosRepositoryException saat terjadi PostgrestException', () async {
        final mockClient = MockSupabaseClient(
          onFrom: (table) {
            return FakeSupabaseQueryBuilder(
              onDelete: () {
                return FakePostgrestFilterBuilder(
                  Future.error(const PostgrestException(message: 'RLS violation')),
                );
              },
            );
          },
        );

        final repository = KosRepository(client: mockClient);

        expect(
          repository.deleteKos('k01'),
          throwsA(
            isA<KosRepositoryException>().having(
              (e) => e.message,
              'message',
              contains('RLS violation'),
            ),
          ),
        );
      });
    });
  });
}
