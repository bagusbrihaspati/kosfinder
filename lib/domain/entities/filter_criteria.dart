import '../../data/models/kos_model.dart';

/// Entitas kriteria penyaringan (filter) katalog kos publik (T09).
///
/// Menyimpan parameter penyaringan berdasarkan:
/// - [type]: Tipe kos ('putra', 'putri', 'campur', atau null/'semua' jika tidak difilter).
/// - [minPrice]: Batas minimum harga bulanan (Rupiah).
/// - [maxPrice]: Batas maksimum harga bulanan (Rupiah).
/// - [facilityWifi]: Filter fasilitas Wi-Fi (harus tersedia jika true).
/// - [facilityAc]: Filter fasilitas AC (harus tersedia jika true).
/// - [facilityInsideBathroom]: Filter fasilitas Kamar Mandi Dalam (harus tersedia jika true).
/// - [facilityBed]: Filter fasilitas Kasur (harus tersedia jika true).
/// - [facilityMotorcycleParking]: Filter fasilitas Parkir Motor (harus tersedia jika true).
class FilterCriteria {
  final String? type;
  final int? minPrice;
  final int? maxPrice;
  final bool facilityWifi;
  final bool facilityAc;
  final bool facilityInsideBathroom;
  final bool facilityBed;
  final bool facilityMotorcycleParking;

  const FilterCriteria({
    this.type,
    this.minPrice,
    this.maxPrice,
    this.facilityWifi = false,
    this.facilityAc = false,
    this.facilityInsideBathroom = false,
    this.facilityBed = false,
    this.facilityMotorcycleParking = false,
  });

  /// True jika filter tipe kos aktif (bukan null, bukan kosong, dan bukan 'semua').
  bool get isTypeActive =>
      type != null &&
      type!.trim().isNotEmpty &&
      type!.trim().toLowerCase() != 'semua';

  /// True jika filter harga minimum aktif (> 0).
  bool get isMinPriceActive => minPrice != null && minPrice! > 0;

  /// True jika filter harga maksimum aktif (> 0).
  bool get isMaxPriceActive => maxPrice != null && maxPrice! > 0;

  /// Menghitung total jumlah kriteria filter yang sedang aktif (T09).
  int get activeFiltersCount {
    int count = 0;
    if (isTypeActive) count++;
    if (isMinPriceActive) count++;
    if (isMaxPriceActive) count++;
    if (facilityWifi) count++;
    if (facilityAc) count++;
    if (facilityInsideBathroom) count++;
    if (facilityBed) count++;
    if (facilityMotorcycleParking) count++;
    return count;
  }

  /// True jika minimal ada 1 kriteria filter yang aktif.
  bool get isActive => activeFiltersCount > 0;

  /// Mengevaluasi apakah data [Kos] memenuhi seluruh kriteria filter aktif (logika AND).
  bool matches(Kos kos) {
    // Filter tipe kos (case-insensitive)
    if (isTypeActive &&
        kos.type.trim().toLowerCase() != type!.trim().toLowerCase()) {
      return false;
    }

    // Filter batas harga minimum
    if (isMinPriceActive && kos.pricePerMonth < minPrice!) {
      return false;
    }

    // Filter batas harga maksimum
    if (isMaxPriceActive && kos.pricePerMonth > maxPrice!) {
      return false;
    }

    // Filter 5 fasilitas dengan logika AND
    if (facilityWifi && !kos.facilityWifi) {
      return false;
    }
    if (facilityAc && !kos.facilityAc) {
      return false;
    }
    if (facilityInsideBathroom && !kos.facilityInsideBathroom) {
      return false;
    }
    if (facilityBed && !kos.facilityBed) {
      return false;
    }
    if (facilityMotorcycleParking && !kos.facilityMotorcycleParking) {
      return false;
    }

    return true;
  }

  /// Membuat salinan [FilterCriteria] dengan opsi mengubah sebagian parameter.
  FilterCriteria copyWith({
    String? type,
    int? minPrice,
    int? maxPrice,
    bool? facilityWifi,
    bool? facilityAc,
    bool? facilityInsideBathroom,
    bool? facilityBed,
    bool? facilityMotorcycleParking,
    bool clearType = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return FilterCriteria(
      type: clearType ? null : (type ?? this.type),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      facilityWifi: facilityWifi ?? this.facilityWifi,
      facilityAc: facilityAc ?? this.facilityAc,
      facilityInsideBathroom:
          facilityInsideBathroom ?? this.facilityInsideBathroom,
      facilityBed: facilityBed ?? this.facilityBed,
      facilityMotorcycleParking:
          facilityMotorcycleParking ?? this.facilityMotorcycleParking,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FilterCriteria &&
          runtimeType == other.runtimeType &&
          type?.toLowerCase() == other.type?.toLowerCase() &&
          minPrice == other.minPrice &&
          maxPrice == other.maxPrice &&
          facilityWifi == other.facilityWifi &&
          facilityAc == other.facilityAc &&
          facilityInsideBathroom == other.facilityInsideBathroom &&
          facilityBed == other.facilityBed &&
          facilityMotorcycleParking == other.facilityMotorcycleParking;

  @override
  int get hashCode =>
      (type?.toLowerCase().hashCode ?? 0) ^
      (minPrice?.hashCode ?? 0) ^
      (maxPrice?.hashCode ?? 0) ^
      facilityWifi.hashCode ^
      facilityAc.hashCode ^
      facilityInsideBathroom.hashCode ^
      facilityBed.hashCode ^
      facilityMotorcycleParking.hashCode;
}
