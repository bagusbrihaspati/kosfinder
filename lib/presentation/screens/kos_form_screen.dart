import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/owner_kos_provider.dart';

/// Halaman Formulir Tambah dan Edit Kos (T18 & T19 / US05 & US06).
///
/// Mendukung mode tambah (jika [kos] bernilai null) dan mode edit (jika [kos] diberikan).
/// Melakukan validasi menyeluruh terhadap field wajib, rentang harga, kamar, kontak,
/// 5 checkbox fasilitas, serta menyimpan data via [OwnerKosProvider].
class KosFormScreen extends StatefulWidget {
  final Kos? kos;
  final OwnerKosProvider? ownerKosProvider;
  final KosRepository? kosRepository;
  final String? ownerId;

  const KosFormScreen({
    super.key,
    this.kos,
    this.ownerKosProvider,
    this.kosRepository,
    this.ownerId,
  });

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _roomsController;
  late final TextEditingController _areaController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _contactController;

  late String _selectedType;
  late bool _facilityWifi;
  late bool _facilityAc;
  late bool _facilityInsideBathroom;
  late bool _facilityBed;
  late bool _facilityMotorcycleParking;

  bool _isSaving = false;

  bool get _isEdit => widget.kos != null;

  @override
  void initState() {
    super.initState();
    final item = widget.kos;

    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item != null ? item.pricePerMonth.toString() : '',
    );
    _roomsController = TextEditingController(
      text: item != null ? item.availableRooms.toString() : '1',
    );
    _areaController = TextEditingController(text: item?.area ?? '');
    _addressController = TextEditingController(text: item?.address ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _contactController = TextEditingController(text: item?.contactNumber ?? '');

    _selectedType = (item != null && item.type.isNotEmpty)
        ? item.type.toLowerCase()
        : 'putra';

    _facilityWifi = item?.facilityWifi ?? false;
    _facilityAc = item?.facilityAc ?? false;
    _facilityInsideBathroom = item?.facilityInsideBathroom ?? false;
    _facilityBed = item?.facilityBed ?? false;
    _facilityMotorcycleParking = item?.facilityMotorcycleParking ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _roomsController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  OwnerKosProvider _getProvider() {
    if (widget.ownerKosProvider != null) {
      return widget.ownerKosProvider!;
    }
    try {
      return Provider.of<OwnerKosProvider>(context, listen: false);
    } catch (_) {
      return OwnerKosProvider(repository: widget.kosRepository);
    }
  }

  String _getEffectiveOwnerId() {
    if (widget.ownerId != null && widget.ownerId!.isNotEmpty) {
      return widget.ownerId!;
    }
    if (widget.kos != null && widget.kos!.ownerId.isNotEmpty) {
      return widget.kos!.ownerId;
    }
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.currentUserId.isNotEmpty) {
        return auth.currentUserId;
      }
    } catch (_) {}
    return '';
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = _getProvider();
    final ownerId = _getEffectiveOwnerId();

    final kosData = Kos(
      id: widget.kos?.id ?? '',
      ownerId: ownerId,
      name: _nameController.text.trim(),
      type: _selectedType,
      pricePerMonth: int.tryParse(
            _priceController.text.trim().replaceAll('.', '').replaceAll(',', ''),
          ) ??
          0,
      availableRooms: int.tryParse(_roomsController.text.trim()) ?? 0,
      area: _areaController.text.trim(),
      address: _addressController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      contactNumber: _contactController.text.trim(),
      facilityWifi: _facilityWifi,
      facilityAc: _facilityAc,
      facilityInsideBathroom: _facilityInsideBathroom,
      facilityBed: _facilityBed,
      facilityMotorcycleParking: _facilityMotorcycleParking,
    );

    bool success;
    if (_isEdit) {
      success = await provider.updateKos(kosData);
    } else {
      success = await provider.createKos(kosData);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      final message = _isEdit
          ? 'Data kos berhasil diperbarui'
          : 'Kos berhasil ditambahkan';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.pop(context, true);
    } else {
      final errorMsg = provider.errorMessage ??
          (_isEdit
              ? 'Gagal memperbarui data karena masalah jaringan.'
              : 'Gagal menyimpan data karena masalah jaringan.');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Kos' : 'Tambah Kos'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // 1. Nama Kos
              TextFormField(
                key: const Key('kos_form_name_field'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos *',
                  hintText: 'Contoh: Kos Melati Pogung',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home_work_outlined),
                ),
                validator: KosFormValidator.validateName,
              ),
              const SizedBox(height: 16),

              // 2. Tipe Kos
              DropdownButtonFormField<String>(
                key: const Key('kos_form_type_dropdown'),
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipe Kos *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'putra', child: Text('Putra')),
                  DropdownMenuItem(value: 'putri', child: Text('Putri')),
                  DropdownMenuItem(value: 'campur', child: Text('Campur')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
                validator: KosFormValidator.validateType,
              ),
              const SizedBox(height: 16),

              // 3. Harga Sewa Bulanan
              TextFormField(
                key: const Key('kos_form_price_field'),
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Sewa per Bulan *',
                  hintText: '1500000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: KosFormValidator.validatePrice,
              ),
              const SizedBox(height: 16),

              // 4. Jumlah Kamar Tersedia
              TextFormField(
                key: const Key('kos_form_rooms_field'),
                controller: _roomsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kamar Tersedia *',
                  hintText: '0 jika kos penuh',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                validator: KosFormValidator.validateAvailableRooms,
              ),
              const SizedBox(height: 16),

              // 5. Area / Kampus
              TextFormField(
                key: const Key('kos_form_area_field'),
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Area / Kampus *',
                  hintText: 'Contoh: Pogung Baru, Dekat UGM',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                validator: KosFormValidator.validateArea,
              ),
              const SizedBox(height: 16),

              // 6. Alamat Lengkap
              TextFormField(
                key: const Key('kos_form_address_field'),
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap *',
                  hintText: 'Jl. Pogung Baru Blok F No. 12',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.pin_drop_outlined),
                ),
                validator: KosFormValidator.validateAddress,
              ),
              const SizedBox(height: 16),

              // 7. Nomor Kontak Pemilik
              TextFormField(
                key: const Key('kos_form_contact_field'),
                controller: _contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor Kontak Pemilik *',
                  hintText: '08123456789 atau +628123456789',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: KosFormValidator.validateContact,
              ),
              const SizedBox(height: 16),

              // 8. Deskripsi (Opsional)
              TextFormField(
                key: const Key('kos_form_description_field'),
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tambahan (Opsional)',
                  hintText: 'Fasilitas umum, aturan jam malam, dll.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: KosFormValidator.validateDescription,
              ),
              const SizedBox(height: 24),

              // 9. Fasilitas Kos (5 Checkbox)
              Text(
                'Fasilitas Kos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    CheckboxListTile(
                      key: const Key('kos_form_facility_wifi'),
                      title: const Text('WiFi'),
                      secondary: const Icon(Icons.wifi),
                      value: _facilityWifi,
                      onChanged: (val) {
                        setState(() {
                          _facilityWifi = val ?? false;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    CheckboxListTile(
                      key: const Key('kos_form_facility_ac'),
                      title: const Text('AC (Air Conditioner)'),
                      secondary: const Icon(Icons.ac_unit),
                      value: _facilityAc,
                      onChanged: (val) {
                        setState(() {
                          _facilityAc = val ?? false;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    CheckboxListTile(
                      key: const Key('kos_form_facility_inside_bathroom'),
                      title: const Text('Kamar Mandi Dalam'),
                      secondary: const Icon(Icons.bathtub_outlined),
                      value: _facilityInsideBathroom,
                      onChanged: (val) {
                        setState(() {
                          _facilityInsideBathroom = val ?? false;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    CheckboxListTile(
                      key: const Key('kos_form_facility_bed'),
                      title: const Text('Kasur'),
                      secondary: const Icon(Icons.bed_outlined),
                      value: _facilityBed,
                      onChanged: (val) {
                        setState(() {
                          _facilityBed = val ?? false;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    CheckboxListTile(
                      key: const Key('kos_form_facility_motorcycle_parking'),
                      title: const Text('Parkir Motor'),
                      secondary: const Icon(Icons.two_wheeler_outlined),
                      value: _facilityMotorcycleParking,
                      onChanged: (val) {
                        setState(() {
                          _facilityMotorcycleParking = val ?? false;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 10. Tombol Simpan
              FilledButton.icon(
                key: const Key('save_kos_button'),
                onPressed: _isSaving ? null : _handleSave,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (_isEdit ? 'Simpan Perubahan' : 'Simpan Kos'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );
  }
}
