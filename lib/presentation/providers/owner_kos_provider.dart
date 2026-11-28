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

/// Provider pengelola daftar properti kos milik pemilik yang login (T15 & T16).
class OwnerKosProvider extends ChangeNotifier {
  final KosRepository _repository;

  OwnerKosStatus _status = OwnerKosStatus.initial;
  List<Kos> _kosList = [];
  String? _errorMessage;

  OwnerKosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  /// Status pemuatan saat ini.
  OwnerKosStatus get status => _status;

  /// Daftar kos milik pemilik yang berhasil dimuat.
  List<Kos> get kosList => List.unmodifiable(_kosList);

  /// Pesan kesalahan jika terjadi kegagalan pemuatan.
  String? get errorMessage => _errorMessage;

  bool get isInitial => _status == OwnerKosStatus.initial;
  bool get isLoading => _status == OwnerKosStatus.loading;
  bool get isLoaded => _status == OwnerKosStatus.loaded;
  bool get isEmpty => _status == OwnerKosStatus.empty;
  bool get isError => _status == OwnerKosStatus.error;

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
      _errorMessage = 'Gagal memuat data kos milik Anda. Periksa koneksi internet Anda.';
      notifyListeners();
    }
  }
}
