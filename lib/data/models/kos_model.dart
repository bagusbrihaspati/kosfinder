/// Model entitas Kos yang merepresentasikan tabel `kos` pada Supabase.
class Kos {
  final String id;
  final String ownerId;
  final String name;
  final String type;
  final int pricePerMonth;
  final int availableRooms;
  final String area;
  final String address;
  final String? description;
  final String contactNumber;
  final bool facilityWifi;
  final bool facilityAc;
  final bool facilityInsideBathroom;
  final bool facilityBed;
  final bool facilityMotorcycleParking;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    required this.pricePerMonth,
    this.availableRooms = 0,
    required this.area,
    required this.address,
    this.description,
    required this.contactNumber,
    this.facilityWifi = false,
    this.facilityAc = false,
    this.facilityInsideBathroom = false,
    this.facilityBed = false,
    this.facilityMotorcycleParking = false,
    this.createdAt,
    this.updatedAt,
  });

  /// True jika ketersediaan kamar 0 atau kurang (status "Penuh").
  bool get isFull => availableRooms <= 0;

  /// Membuat instance [Kos] dari Map/JSON.
  factory Kos.fromJson(Map<String, dynamic> json) {
    return Kos(
      id: json['id'] as String? ?? '',
      ownerId: json['owner_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      pricePerMonth: (json['price_per_month'] as num?)?.toInt() ?? 0,
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      area: json['area'] as String? ?? '',
      address: json['address'] as String? ?? '',
      description: json['description'] as String?,
      contactNumber: json['contact_number'] as String? ?? '',
      facilityWifi: json['facility_wifi'] as bool? ?? false,
      facilityAc: json['facility_ac'] as bool? ?? false,
      facilityInsideBathroom: json['facility_inside_bathroom'] as bool? ?? false,
      facilityBed: json['facility_bed'] as bool? ?? false,
      facilityMotorcycleParking:
          json['facility_motorcycle_parking'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  /// Mengubah instance [Kos] menjadi Map/JSON sesuai skema tabel Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'type': type,
      'price_per_month': pricePerMonth,
      'available_rooms': availableRooms,
      'area': area,
      'address': address,
      'description': description,
      'contact_number': contactNumber,
      'facility_wifi': facilityWifi,
      'facility_ac': facilityAc,
      'facility_inside_bathroom': facilityInsideBathroom,
      'facility_bed': facilityBed,
      'facility_motorcycle_parking': facilityMotorcycleParking,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Salinan objek [Kos] dengan modifikasi atribut tertentu.
  Kos copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? type,
    int? pricePerMonth,
    int? availableRooms,
    String? area,
    String? address,
    String? description,
    String? contactNumber,
    bool? facilityWifi,
    bool? facilityAc,
    bool? facilityInsideBathroom,
    bool? facilityBed,
    bool? facilityMotorcycleParking,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      type: type ?? this.type,
      pricePerMonth: pricePerMonth ?? this.pricePerMonth,
      availableRooms: availableRooms ?? this.availableRooms,
      area: area ?? this.area,
      address: address ?? this.address,
      description: description ?? this.description,
      contactNumber: contactNumber ?? this.contactNumber,
      facilityWifi: facilityWifi ?? this.facilityWifi,
      facilityAc: facilityAc ?? this.facilityAc,
      facilityInsideBathroom:
          facilityInsideBathroom ?? this.facilityInsideBathroom,
      facilityBed: facilityBed ?? this.facilityBed,
      facilityMotorcycleParking:
          facilityMotorcycleParking ?? this.facilityMotorcycleParking,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Kos &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ownerId == other.ownerId &&
          name == other.name &&
          type == other.type &&
          pricePerMonth == other.pricePerMonth &&
          availableRooms == other.availableRooms &&
          area == other.area &&
          address == other.address &&
          description == other.description &&
          contactNumber == other.contactNumber &&
          facilityWifi == other.facilityWifi &&
          facilityAc == other.facilityAc &&
          facilityInsideBathroom == other.facilityInsideBathroom &&
          facilityBed == other.facilityBed &&
          facilityMotorcycleParking == other.facilityMotorcycleParking &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      ownerId.hashCode ^
      name.hashCode ^
      type.hashCode ^
      pricePerMonth.hashCode ^
      availableRooms.hashCode ^
      area.hashCode ^
      address.hashCode ^
      (description?.hashCode ?? 0) ^
      contactNumber.hashCode ^
      facilityWifi.hashCode ^
      facilityAc.hashCode ^
      facilityInsideBathroom.hashCode ^
      facilityBed.hashCode ^
      facilityMotorcycleParking.hashCode ^
      (createdAt?.hashCode ?? 0) ^
      (updatedAt?.hashCode ?? 0);
}
