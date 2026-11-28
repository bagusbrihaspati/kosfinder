import 'dart:io';

import 'package:kosfinder/data/models/kos_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Kelas exception khusus untuk kesalahan pada [KosRepository].
class KosRepositoryException implements Exception {
  final String message;
  final dynamic originalError;

  const KosRepositoryException(this.message, [this.originalError]);

  @override
  String toString() => 'KosRepositoryException: $message';
}

/// Repository untuk mengabstraksi pemanggilan query data kos ke backend Supabase.
class KosRepository {
  /// Klien Supabase opsional (digunakan untuk pengujian atau custom instance).
  final SupabaseClient? client;

  /// Inisialisasi [KosRepository] dengan [SupabaseClient] opsional untuk pengujian.
  KosRepository({this.client});

  SupabaseClient get _supabase => client ?? Supabase.instance.client;

  /// Mengambil seluruh data kos dari tabel `kos` di database Supabase (load-all).
  ///
  /// Mengembalikan list [Kos] yang diurutkan berdasarkan `created_at` secara descending.
  /// Melempar [KosRepositoryException] jika terjadi kesalahan jaringan atau query database.
  Future<List<Kos>> getAllKos() async {
    try {
      final response = await _supabase
          .from('kos')
          .select()
          .order('created_at', ascending: false);

      final data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on SocketException catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data. Periksa koneksi internet Anda.',
        e,
      );
    } on PostgrestException catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data dari database: ${e.message}',
        e,
      );
    } on KosRepositoryException {
      rethrow;
    } catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data. Periksa koneksi internet Anda.',
        e,
      );
    }
  }

  /// Mengambil seluruh data kos milik pemilik tertentu ([ownerId]) dari database Supabase.
  ///
  /// Mengembalikan list [Kos] yang diurutkan berdasarkan `created_at` secara descending.
  /// Melempar [KosRepositoryException] jika terjadi kesalahan jaringan atau query database.
  Future<List<Kos>> getKosByOwnerId(String ownerId) async {
    try {
      final response = await _supabase
          .from('kos')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      final data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on SocketException catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data. Periksa koneksi internet Anda.',
        e,
      );
    } on PostgrestException catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data dari database: ${e.message}',
        e,
      );
    } on KosRepositoryException {
      rethrow;
    } catch (e) {
      throw KosRepositoryException(
        'Gagal memuat data. Periksa koneksi internet Anda.',
        e,
      );
    }
  }

  /// Alias untuk [getKosByOwnerId] untuk keselarasan dengan dokumen spesifikasi.
  Future<List<Kos>> getKosByOwner(String ownerId) => getKosByOwnerId(ownerId);
}
