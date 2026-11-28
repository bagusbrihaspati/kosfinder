import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';
import '../../data/models/kos_model.dart';

/// Komponen UI kartu untuk menampilkan ringkasan data kos pada katalog publik (T06).
///
/// Mendukung aksi interaksi ketukan [onTap] untuk navigasi menuju [KosDetailScreen] (T12).
class KosCard extends StatelessWidget {
  final Kos kos;
  final VoidCallback? onTap;

  const KosCard({
    super.key,
    required this.kos,
    this.onTap,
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

  /// True jika ketersediaan kamar 0 atau kurang (status "Penuh").
  bool get _isFull => kos.availableRooms <= 0 || kos.isFull;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris atas: Nama Kos dan Badge Ketersediaan / Status "Penuh"
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      kos.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildAvailabilityBadge(theme),
                ],
              ),
              const SizedBox(height: 8),

              // Baris kedua: Tipe Kos dan Lokasi Area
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
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Baris bawah: Harga Sewa Bulanan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Harga Sewa',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            CurrencyFormatter.formatRupiah(kos.pricePerMonth),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' / bulan',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Badge penanda status ketersediaan kamar atau label "Penuh".
  Widget _buildAvailabilityBadge(ThemeData theme) {
    if (_isFull) {
      return Container(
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
