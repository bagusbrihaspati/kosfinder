import 'package:intl/intl.dart';

/// Utilitas untuk memformat nilai numerik menjadi format mata uang Rupiah (IDR).
class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// Memformat angka [amount] menjadi format mata uang Rupiah resmi (contoh: "Rp1.500.000").
  static String formatRupiah(num amount) {
    return _rupiahFormat.format(amount);
  }
}
