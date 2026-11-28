import 'package:flutter/foundation.dart';

import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';

/// Enum status pemuatan kos milik pemilik pada [OwnerKosProvider].
enum OwnerKosStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

/// Provider pengelola daftar properti kos milik pemilik yang login (T15, T16, T17, T18, T19, T20).
class OwnerKosProvider extends ChangeNotifier {
  final KosRepository _repository;

  OwnerKosStatus _status = OwnerKosStatus.initial;
  List<Kos> _kosList = [];
  String? _errorMessage;
  bool _isSubmitting = false;

  OwnerKosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  /// Status pemuatan saat ini.
  OwnerKosStatus get status => _status;

  /// Daftar kos milik pemilik yang berhasil dimuat.
  List<Kos> get kosList => List.unmodifiable(_kosList);

  /// Pesan kesalahan jika terjadi kegagalan operasi.
  String? get errorMessage => _errorMessage;

  /// Indikator sedang memproses operasi mutasi create/update/delete.
  bool get isSubmitting => _isSubmitting;

  bool get isInitial => _status == OwnerKosStatus.initial;
  bool get isLoading => _status == OwnerKosStatus.loading;
  bool get isLoaded => _status == OwnerKosStatus.loaded;
  bool get isEmpty => _status == OwnerKosStatus.empty;
  bool get isError => _status == OwnerKosStatus.error;

  /// Membersihkan pesan error.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Mengambil daftar kos yang dimiliki oleh pemilik dengan [ownerId].
  Future<void> fetchOwnerKos(String ownerId) async {
    if (ownerId.trim().isEmpty) {
      _kosList = [];
      _status = OwnerKosStatus.empty;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _status = OwnerKosStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await _repository.getKosByOwnerId(ownerId);
      _kosList = items;
      _status = items.isEmpty ? OwnerKosStatus.empty : OwnerKosStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } on KosRepositoryException catch (e) {
      _status = OwnerKosStatus.error;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      _status = OwnerKosStatus.error;
      _errorMessage =
          'Gagal memuat data kos milik Anda. Periksa koneksi internet Anda.';
      notifyListeners();
    }
  }

  /// Menambahkan kos baru dan langsung memperbarui daftar kos milik pemilik (T17 & T18 / US05).
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika gagal.
  Future<bool> createKos(Kos kos) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createKos(kos);
      _kosList = [created, ..._kosList.where((k) => k.id != created.id)];
      _status = OwnerKosStatus.loaded;
      _errorMessage = null;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosRepositoryException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Gagal menyimpan data karena masalah jaringan.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  /// Memperbarui data kos yang sudah ada dan langsung memperbarui daftar kos lokal (T17 & T19 / US06).
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika gagal.
  Future<bool> updateKos(Kos kos) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _repository.updateKos(kos);
      final index = _kosList.indexWhere((k) => k.id == updated.id);
      if (index != -1) {
        _kosList[index] = updated;
      } else {
        _kosList = [updated, ..._kosList];
      }
      _status = _kosList.isEmpty ? OwnerKosStatus.empty : OwnerKosStatus.loaded;
      _errorMessage = null;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosRepositoryException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui data karena masalah jaringan.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  /// Menghapus data kos secara permanen dan menghapusnya dari daftar kos lokal (T17 & T20 / US07).
  ///
  /// Mengembalikan `true` jika berhasil, atau `false` jika gagal.
  Future<bool> deleteKos(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteKos(id);
      _kosList.removeWhere((k) => k.id == id);
      _status = _kosList.isEmpty ? OwnerKosStatus.empty : OwnerKosStatus.loaded;
      _errorMessage = null;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosRepositoryException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Gagal menghapus data karena masalah jaringan.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
