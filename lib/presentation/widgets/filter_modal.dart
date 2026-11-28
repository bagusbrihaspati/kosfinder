import 'package:flutter/material.dart';

import '../../domain/entities/filter_criteria.dart';

/// Modal bottom sheet untuk penyaringan (filter) katalog kos multi-kriteria (T10).
///
/// Menyediakan kontrol untuk:
/// - Pilihan tipe kos: Semua, Putra, Putri, Campur.
/// - Rentang harga bulanan: Harga Minimum & Harga Maksimum.
/// - 5 Fasilitas tetap (logika AND): Wi-Fi, AC, Kamar Mandi Dalam, Kasur, Parkir Motor.
/// - Tombol "Terapkan Filter" dan "Reset Filter".
class FilterModal extends StatefulWidget {
  final FilterCriteria initialCriteria;
  final ValueChanged<FilterCriteria>? onApply;
  final VoidCallback? onReset;

  const FilterModal({
    super.key,
    this.initialCriteria = const FilterCriteria(),
    this.onApply,
    this.onReset,
  });

  /// Menampilkan [FilterModal] sebagai modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    FilterCriteria initialCriteria = const FilterCriteria(),
    ValueChanged<FilterCriteria>? onApply,
    VoidCallback? onReset,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: FilterModal(
          initialCriteria: initialCriteria,
          onApply: onApply,
          onReset: onReset,
        ),
      ),
    );
  }

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late String _selectedType;
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  late bool _facilityWifi;
  late bool _facilityAc;
  late bool _facilityInsideBathroom;
  late bool _facilityBed;
  late bool _facilityMotorcycleParking;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCriteria;
    _selectedType = (c.type != null && c.type!.isNotEmpty)
        ? c.type!.toLowerCase()
        : 'semua';
    _minPriceController = TextEditingController(
      text: c.minPrice != null && c.minPrice! > 0 ? c.minPrice.toString() : '',
    );
    _maxPriceController = TextEditingController(
      text: c.maxPrice != null && c.maxPrice! > 0 ? c.maxPrice.toString() : '',
    );
    _facilityWifi = c.facilityWifi;
    _facilityAc = c.facilityAc;
    _facilityInsideBathroom = c.facilityInsideBathroom;
    _facilityBed = c.facilityBed;
    _facilityMotorcycleParking = c.facilityMotorcycleParking;
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _handleReset() {
    setState(() {
      _selectedType = 'semua';
      _minPriceController.clear();
      _maxPriceController.clear();
      _facilityWifi = false;
      _facilityAc = false;
      _facilityInsideBathroom = false;
      _facilityBed = false;
      _facilityMotorcycleParking = false;
    });
    widget.onReset?.call();
  }

  void _handleApply() {
    final minPriceText = _minPriceController.text.trim();
    final maxPriceText = _maxPriceController.text.trim();

    final minPriceCleaned = minPriceText.replaceAll(RegExp(r'[^0-9]'), '');
    final maxPriceCleaned = maxPriceText.replaceAll(RegExp(r'[^0-9]'), '');

    final minPrice =
        minPriceCleaned.isNotEmpty ? int.tryParse(minPriceCleaned) : null;
    final maxPrice =
        maxPriceCleaned.isNotEmpty ? int.tryParse(maxPriceCleaned) : null;

    final criteria = FilterCriteria(
      type: _selectedType == 'semua' ? null : _selectedType,
      minPrice: minPrice != null && minPrice > 0 ? minPrice : null,
      maxPrice: maxPrice != null && maxPrice > 0 ? maxPrice : null,
      facilityWifi: _facilityWifi,
      facilityAc: _facilityAc,
      facilityInsideBathroom: _facilityInsideBathroom,
      facilityBed: _facilityBed,
      facilityMotorcycleParking: _facilityMotorcycleParking,
    );

    widget.onApply?.call(criteria);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Drag Handle & Judul
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Kos',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                key: const Key('filter_modal_close_button'),
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),

          // Bagian 1: Tipe Kos
          Text(
            'Tipe Kos',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            children: [
              ChoiceChip(
                key: const Key('filter_chip_type_semua'),
                label: const Text('Semua'),
                selected: _selectedType == 'semua',
                onSelected: (selected) {
                  if (selected) setState(() => _selectedType = 'semua');
                },
              ),
              ChoiceChip(
                key: const Key('filter_chip_type_putra'),
                label: const Text('Putra'),
                selected: _selectedType == 'putra',
                onSelected: (selected) {
                  if (selected) setState(() => _selectedType = 'putra');
                },
              ),
              ChoiceChip(
                key: const Key('filter_chip_type_putri'),
                label: const Text('Putri'),
                selected: _selectedType == 'putri',
                onSelected: (selected) {
                  if (selected) setState(() => _selectedType = 'putri');
                },
              ),
              ChoiceChip(
                key: const Key('filter_chip_type_campur'),
                label: const Text('Campur'),
                selected: _selectedType == 'campur',
                onSelected: (selected) {
                  if (selected) setState(() => _selectedType = 'campur');
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bagian 2: Rentang Harga Bulanan
          Text(
            'Rentang Harga Bulanan (Rp)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('filter_min_price_field'),
                  controller: _minPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Minimum',
                    prefixText: 'Rp ',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('filter_max_price_field'),
                  controller: _maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Maksimum',
                    prefixText: 'Rp ',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bagian 3: 5 Fasilitas Tetap (Logika AND)
          Text(
            'Fasilitas (Wajib Ada)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            key: const Key('filter_facility_wifi'),
            value: _facilityWifi,
            title: const Text('Wi-Fi'),
            secondary: const Icon(Icons.wifi, size: 20),
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _facilityWifi = val ?? false),
          ),
          CheckboxListTile(
            key: const Key('filter_facility_ac'),
            value: _facilityAc,
            title: const Text('AC'),
            secondary: const Icon(Icons.ac_unit, size: 20),
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _facilityAc = val ?? false),
          ),
          CheckboxListTile(
            key: const Key('filter_facility_inside_bathroom'),
            value: _facilityInsideBathroom,
            title: const Text('Kamar Mandi Dalam'),
            secondary: const Icon(Icons.bathtub_outlined, size: 20),
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) =>
                setState(() => _facilityInsideBathroom = val ?? false),
          ),
          CheckboxListTile(
            key: const Key('filter_facility_bed'),
            value: _facilityBed,
            title: const Text('Kasur'),
            secondary: const Icon(Icons.single_bed_outlined, size: 20),
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _facilityBed = val ?? false),
          ),
          CheckboxListTile(
            key: const Key('filter_facility_motorcycle_parking'),
            value: _facilityMotorcycleParking,
            title: const Text('Parkir Motor'),
            secondary: const Icon(Icons.two_wheeler_outlined, size: 20),
            dense: true,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) =>
                setState(() => _facilityMotorcycleParking = val ?? false),
          ),
          const SizedBox(height: 20),

          // Bagian 4: Tombol Aksi (Reset & Terapkan)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('reset_filter_button'),
                  onPressed: _handleReset,
                  child: const Text('Reset Filter'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  key: const Key('apply_filter_button'),
                  onPressed: _handleApply,
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
