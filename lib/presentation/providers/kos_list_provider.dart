import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';

/// Status siklus state katalog kos publik pada [KosListProvider].
enum KosListStatus {
  /// State awal saat provider baru dibuat.
  initial,

  /// Sedang memuat seluruh data kos dari database (load-all).
  loading,

  /// Berhasil memuat data kos dan terdapat minimal satu data.
  loaded,

  /// Berhasil memuat data namun tabel kos masih kosong.
  empty,

  /// Terjadi kesalahan saat memuat data (koneksi terputus/konfigurasi).
  error,
}

/// Provider untuk mengelola state katalog kos publik (T07).
///
/// Mengelola siklus state katalog kos:
/// - [KosListStatus.initial]: Kondisi awal.
/// - [KosListStatus.loading]: Proses memuat data (load-all).
/// - [KosListStatus.loaded]: Data berhasil dimuat dan siap ditampilkan.
/// - [KosListStatus.empty]: Data berhasil diambil namun belum ada kos terdaftar.
/// - [KosListStatus.error]: Terjadi kesalahan jaringan/database dengan opsi retry.
class KosListProvider extends ChangeNotifier {
  final KosRepository _repository;

  /// Inisialisasi [KosListProvider] dengan [KosRepository] opsional.
  KosListProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  KosListStatus _status = KosListStatus.initial;
  List<Kos> _kosList = [];
  String? _errorMessage;
  String _searchQuery = '';

  /// Status state katalog saat ini.
  KosListStatus get status => _status;

  /// Kata kunci pencarian teks bebas saat ini.
  String get searchQuery => _searchQuery;

  /// True jika sedang ada kata kunci pencarian aktif.
  bool get isSearching => _searchQuery.trim().isNotEmpty;

  /// Seluruh data kos asli yang dimuat dari database tanpa filter pencarian.
  List<Kos> get allKos => List.unmodifiable(_kosList);

  /// Daftar kos yang ditampilkan setelah pencocokan teks bebas (T08).
  ///
  /// Melakukan pencocokan case-insensitive terhadap [name], [area], dan [address].
  List<Kos> get kosList {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_kosList);
    }
    return List.unmodifiable(
      _kosList.where((kos) {
        final matchesName = kos.name.toLowerCase().contains(query);
        final matchesArea = kos.area.toLowerCase().contains(query);
        final matchesAddress = kos.address.toLowerCase().contains(query);
        return matchesName || matchesArea || matchesAddress;
      }),
    );
  }

  /// True jika proses pencarian aktif namun tidak ada data yang cocok (T08 / US02-AC2).
  bool get isSearchEmpty => isLoaded && isSearching && kosList.isEmpty;

  /// Pesan kesalahan jika terjadi kegagalan pengambilan data.
  String? get errorMessage => _errorMessage;

  /// True jika provider berada pada state awal.
  bool get isInitial => _status == KosListStatus.initial;

  /// True jika proses pengambilan data sedang berlangsung.
  bool get isLoading => _status == KosListStatus.loading;

  /// True jika data berhasil dimuat dan terdapat item kos.
  bool get isLoaded => _status == KosListStatus.loaded;

  /// True jika query berhasil namun tidak ada data kos.
  bool get isEmpty => _status == KosListStatus.empty;

  /// True jika terjadi kesalahan jaringan atau query.
  bool get isError => _status == KosListStatus.error;

  /// Repository yang digunakan oleh provider.
  KosRepository get repository => _repository;

  /// Memeriksa apakah aplikasi dapat melakukan koneksi ke Supabase.
  bool _canAttemptConnection() {
    if (AppConfig.isConfigured) return true;
    if (_repository.client != null) return true;
    if (_repository.runtimeType != KosRepository) return true;
    return false;
  }

  /// Mengambil seluruh data kos publik dari database (load-all).
  ///
  /// Mengatur [_status] menjadi [KosListStatus.loading], kemudian memperbarui
  /// menjadi [KosListStatus.loaded], [KosListStatus.empty], atau [KosListStatus.error].
  Future<void> fetchAllKos() async {
    _status = KosListStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (!_canAttemptConnection()) {
        _status = KosListStatus.error;
        _errorMessage =
            'Supabase belum terkonfigurasi. Jalankan aplikasi dengan parameter --dart-define=SUPABASE_URL=... dan --dart-define=SUPABASE_ANON_KEY=...';
        _kosList = [];
        return;
      }

      final items = await _repository.getAllKos();
      _kosList = items;
      if (items.isEmpty) {
        _status = KosListStatus.empty;
      } else {
        _status = KosListStatus.loaded;
      }
      _errorMessage = null;
    } on KosRepositoryException catch (e) {
      _status = KosListStatus.error;
      _errorMessage = e.message;
      _kosList = [];
    } catch (_) {
      _status = KosListStatus.error;
      _errorMessage = 'Gagal memuat data. Periksa koneksi internet Anda.';
      _kosList = [];
    } finally {
      notifyListeners();
    }
  }

  /// Mengatur kata kunci pencarian teks bebas (case-insensitive) (T08).
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  /// Menghapus kata kunci pencarian / reset pencarian (T08).
  void clearSearch() {
    if (_searchQuery.isNotEmpty) {
      _searchQuery = '';
      notifyListeners();
    }
  }

  /// Mencoba kembali pengambilan seluruh data kos publik.
  Future<void> retry() => fetchAllKos();
}
