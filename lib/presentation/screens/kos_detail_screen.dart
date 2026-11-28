import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';
import '../../data/models/kos_model.dart';
import '../widgets/facility_item_widget.dart';

/// Halaman Detail Kos (T11).
///
/// Menampilkan informasi lengkap properti kos publik:
/// - Nama kos, tipe kos, dan status ketersediaan kamar / badge "Penuh".
/// - Harga sewa bulanan dalam format Rupiah resmi.
/// - Lokasi: Area dan Alamat lengkap.
/// - Deskripsi kos.
/// - 5 Fasilitas tetap dengan penanda aktif maupun tidak aktif.
/// - Nomor kontak pemilik menggunakan [SelectableText] agar mudah disalin (US01-AC2, NFR-3).
class KosDetailScreen extends StatelessWidget {
  final Kos kos;

  const KosDetailScreen({
    super.key,
    required this.kos,
  });

  /// Mengubah tipe kos menjadi huruf kapital di awal kata (contoh: "putri" -> "Putri").
  String get _formattedType {
    if (kos.type.isEmpty) return '';
    return kos.type[0].toUpperCase() + kos.type.substring(1).toLowerCase();
  }

  /// Warna teks dan aksen berdasarkan tipe kos.
  Color _getTypeColor(ThemeData theme) {
    switch (kos.type.toLowerCase()) {
      case 'putra':
        return Colors.blue.shade700;
      case 'putri':
        return Colors.pink.shade600;
      case 'campur':
        return Colors.purple.shade600;
      default:
        return theme.colorScheme.primary;
    }
  }

  /// Warna latar belakang badge tipe kos.
  Color _getTypeBackgroundColor() {
    switch (kos.type.toLowerCase()) {
      case 'putra':
        return Colors.blue.shade50;
      case 'putri':
        return Colors.pink.shade50;
      case 'campur':
        return Colors.purple.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  /// True jika kamar penuh (kamar <= 0 atau isFull == true).
  bool get _isFull => kos.availableRooms <= 0 || kos.isFull;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Properti: Nama Kos, Tipe & Ketersediaan
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              kos.name,
                              key: const Key('detail_kos_name'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildAvailabilityBadge(theme),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildTypeBadge(theme),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              kos.area,
                              key: const Key('detail_kos_area'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      // Harga Bulanan
                      Text(
                        'Harga Sewa Bulanan',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            CurrencyFormatter.formatRupiah(kos.pricePerMonth),
                            key: const Key('detail_kos_price'),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' / bulan',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Alamat Lengkap
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.home_outlined,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Alamat Lengkap',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kos.address,
                        key: const Key('detail_kos_address'),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Deskripsi
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Deskripsi',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (kos.description != null &&
                                kos.description!.trim().isNotEmpty)
                            ? kos.description!
                            : 'Tidak ada deskripsi.',
                        key: const Key('detail_kos_description'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: (kos.description != null &&
                                  kos.description!.trim().isNotEmpty)
                              ? null
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Fasilitas Kos (5 Fasilitas)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Fasilitas Kos',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FacilityItemWidget(
                            key: const Key('detail_facility_wifi'),
                            icon: Icons.wifi,
                            label: 'Wi-Fi',
                            isAvailable: kos.facilityWifi,
                          ),
                          FacilityItemWidget(
                            key: const Key('detail_facility_ac'),
                            icon: Icons.ac_unit,
                            label: 'AC',
                            isAvailable: kos.facilityAc,
                          ),
                          FacilityItemWidget(
                            key: const Key('detail_facility_inside_bathroom'),
                            icon: Icons.bathtub_outlined,
                            label: 'Kamar Mandi Dalam',
                            isAvailable: kos.facilityInsideBathroom,
                          ),
                          FacilityItemWidget(
                            key: const Key('detail_facility_bed'),
                            icon: Icons.single_bed_outlined,
                            label: 'Kasur',
                            isAvailable: kos.facilityBed,
                          ),
                          FacilityItemWidget(
                            key: const Key('detail_facility_motorcycle_parking'),
                            icon: Icons.two_wheeler_outlined,
                            label: 'Parkir Motor',
                            isAvailable: kos.facilityMotorcycleParking,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Informasi Kontak Pemilik (SelectableText - NFR-3 / US01-AC2)
              Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.primaryContainer.withAlpha(50),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.contact_phone_outlined,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Kontak Pemilik',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nomor dapat disalin langsung:',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        kos.contactNumber,
                        key: const Key('detail_kos_contact_selectable'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Badge ketersediaan kamar atau label status "Penuh".
  Widget _buildAvailabilityBadge(ThemeData theme) {
    if (_isFull) {
      return Container(
        key: const Key('detail_badge_penuh'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Text(
          'Penuh',
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.red.shade800,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      key: const Key('detail_badge_available_rooms'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Text(
        '${kos.availableRooms} kamar tersedia',
        style: theme.textTheme.labelSmall?.copyWith(
          color: Colors.green.shade800,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Badge tipe kos (Putra / Putri / Campur).
  Widget _buildTypeBadge(ThemeData theme) {
    return Container(
      key: const Key('detail_badge_type'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getTypeBackgroundColor(),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _formattedType,
        style: theme.textTheme.labelSmall?.copyWith(
          color: _getTypeColor(theme),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
