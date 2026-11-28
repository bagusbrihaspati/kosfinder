/// Kelas utilitas untuk validasi input formulir properti kos (T17 & T18).
///
/// Memvalidasi seluruh aturan bisnis sesuai spesifikasi PRD & ARCHITECTURE:
/// - Nama: 1-100 karakter, wajib diisi.
/// - Tipe: wajib salah satu dari 'putra', 'putri', atau 'campur'.
/// - Harga sewa: angka Rp100.000 s.d. Rp50.000.000.
/// - Ketersediaan kamar: angka bulat non-negatif (>= 0).
/// - Area & Alamat: 1-200 karakter, wajib diisi.
/// - Deskripsi: opsional, maksimal 500 karakter jika diisi.
/// - Kontak: 10-15 digit, diawali format '08' atau '+62'.
class KosFormValidator {
  const KosFormValidator._();

  /// Memvalidasi nama kos.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama kos wajib diisi';
    }
    if (value.trim().length > 100) {
      return 'Nama kos maksimal 100 karakter';
    }
    return null;
  }

  /// Memvalidasi tipe kos.
  static String? validateType(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tipe kos wajib dipilih';
    }
    final normalized = value.trim().toLowerCase();
    if (!['putra', 'putri', 'campur'].contains(normalized)) {
      return 'Tipe kos harus salah satu dari: putra, putri, atau campur';
    }
    return null;
  }

  /// Memvalidasi harga sewa bulanan (Rp100.000 s.d. Rp50.000.000).
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga sewa wajib diisi';
    }
    final parsed = int.tryParse(value.trim().replaceAll('.', '').replaceAll(',', ''));
    if (parsed == null) {
      return 'Harga sewa harus berupa angka valid';
    }
    if (parsed < 100000 || parsed > 50000000) {
      return 'Harga sewa harus antara Rp100.000 s.d. Rp50.000.000';
    }
    return null;
  }

  /// Memvalidasi ketersediaan jumlah kamar (integer >= 0).
  static String? validateAvailableRooms(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jumlah kamar wajib diisi';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return 'Jumlah kamar harus berupa angka bulat';
    }
    if (parsed < 0) {
      return 'Jumlah kamar tidak boleh negatif';
    }
    return null;
  }

  /// Memvalidasi nama area / kampus kos.
  static String? validateArea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Area kos wajib diisi';
    }
    if (value.trim().length > 200) {
      return 'Area kos maksimal 200 karakter';
    }
    return null;
  }

  /// Memvalidasi alamat lengkap kos.
  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat kos wajib diisi';
    }
    if (value.trim().length > 200) {
      return 'Alamat kos maksimal 200 karakter';
    }
    return null;
  }

  /// Memvalidasi deskripsi kos (opsional, maks 500 karakter).
  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (value.trim().length > 500) {
      return 'Deskripsi kos maksimal 500 karakter';
    }
    return null;
  }

  /// Memvalidasi nomor kontak pemilik (format 08 atau +62, 10–15 digit).
  static String? validateContact(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor kontak wajib diisi';
    }
    final clean = value.trim();
    final digitsOnly = clean.startsWith('+') ? clean.substring(1) : clean;
    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return 'Nomor kontak hanya boleh berisi angka';
    }
    if (!clean.startsWith('08') && !clean.startsWith('+62')) {
      return 'Nomor kontak harus diawali 08 atau +62';
    }
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Nomor kontak harus terdiri dari 10-15 digit';
    }
    return null;
  }
}
