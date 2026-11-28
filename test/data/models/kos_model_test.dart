import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';

void main() {
  group('Kos Model', () {
    final sampleJson = <String, dynamic>{
      'id': 'b1c3b2a1-0000-0000-0000-000000000001',
      'owner_id': 'a1b2c3d4-1111-2222-3333-444455556666',
      'name': 'Kos Putri Melati',
      'type': 'putri',
      'price_per_month': 1500000,
      'available_rooms': 3,
      'area': 'Pogung',
      'address': 'Jl. Pogung Kidul No. 12',
      'description': 'Kos putri nyaman dekat kampus',
      'contact_number': '081234567890',
      'facility_wifi': true,
      'facility_ac': true,
      'facility_inside_bathroom': true,
      'facility_bed': true,
      'facility_motorcycle_parking': true,
      'created_at': '2026-01-01T10:00:00.000Z',
      'updated_at': '2026-01-02T10:00:00.000Z',
    };

    test('fromJson berhasil mem-parsing JSON lengkap dengan benar', () {
      final kos = Kos.fromJson(sampleJson);

      expect(kos.id, equals('b1c3b2a1-0000-0000-0000-000000000001'));
      expect(kos.ownerId, equals('a1b2c3d4-1111-2222-3333-444455556666'));
      expect(kos.name, equals('Kos Putri Melati'));
      expect(kos.type, equals('putri'));
      expect(kos.pricePerMonth, equals(1500000));
      expect(kos.availableRooms, equals(3));
      expect(kos.area, equals('Pogung'));
      expect(kos.address, equals('Jl. Pogung Kidul No. 12'));
      expect(kos.description, equals('Kos putri nyaman dekat kampus'));
      expect(kos.contactNumber, equals('081234567890'));
      expect(kos.facilityWifi, isTrue);
      expect(kos.facilityAc, isTrue);
      expect(kos.facilityInsideBathroom, isTrue);
      expect(kos.facilityBed, isTrue);
      expect(kos.facilityMotorcycleParking, isTrue);
      expect(kos.createdAt, equals(DateTime.parse('2026-01-01T10:00:00.000Z')));
      expect(kos.updatedAt, equals(DateTime.parse('2026-01-02T10:00:00.000Z')));
    });

    test('fromJson menggunakan nilai default saat data bernilai null/hilang', () {
      final minimalJson = <String, dynamic>{
        'id': 'kos-123',
        'owner_id': 'owner-456',
        'name': 'Kos Campur Asri',
        'type': 'campur',
        'price_per_month': 800000,
        'area': 'Gejayan',
        'address': 'Jl. Gejayan No. 5',
        'contact_number': '+6281298765432',
      };

      final kos = Kos.fromJson(minimalJson);

      expect(kos.id, equals('kos-123'));
      expect(kos.availableRooms, equals(0));
      expect(kos.description, isNull);
      expect(kos.facilityWifi, isFalse);
      expect(kos.facilityAc, isFalse);
      expect(kos.facilityInsideBathroom, isFalse);
      expect(kos.facilityBed, isFalse);
      expect(kos.facilityMotorcycleParking, isFalse);
      expect(kos.createdAt, isNull);
      expect(kos.updatedAt, isNull);
    });

    test('toJson menghasilkan Map dengan format snake_case sesuai skema Supabase', () {
      final kos = Kos.fromJson(sampleJson);
      final json = kos.toJson();

      expect(json['id'], equals(sampleJson['id']));
      expect(json['owner_id'], equals(sampleJson['owner_id']));
      expect(json['name'], equals(sampleJson['name']));
      expect(json['type'], equals(sampleJson['type']));
      expect(json['price_per_month'], equals(sampleJson['price_per_month']));
      expect(json['available_rooms'], equals(sampleJson['available_rooms']));
      expect(json['area'], equals(sampleJson['area']));
      expect(json['address'], equals(sampleJson['address']));
      expect(json['description'], equals(sampleJson['description']));
      expect(json['contact_number'], equals(sampleJson['contact_number']));
      expect(json['facility_wifi'], isTrue);
      expect(json['facility_ac'], isTrue);
      expect(json['facility_inside_bathroom'], isTrue);
      expect(json['facility_bed'], isTrue);
      expect(json['facility_motorcycle_parking'], isTrue);
      expect(json['created_at'], equals('2026-01-01T10:00:00.000Z'));
      expect(json['updated_at'], equals('2026-01-02T10:00:00.000Z'));
    });

    test('isFull mengembalikan true jika availableRooms <= 0 dan false jika > 0', () {
      final kosFull = Kos.fromJson({
        ...sampleJson,
        'available_rooms': 0,
      });
      final kosAvailable = Kos.fromJson({
        ...sampleJson,
        'available_rooms': 2,
      });

      expect(kosFull.isFull, isTrue);
      expect(kosAvailable.isFull, isFalse);
    });

    test('copyWith membuat objek baru dengan perubahan atribut terpilih', () {
      final original = Kos.fromJson(sampleJson);
      final modified = original.copyWith(
        name: 'Kos Putri Melati 2',
        availableRooms: 0,
        facilityAc: false,
      );

      expect(modified.name, equals('Kos Putri Melati 2'));
      expect(modified.availableRooms, equals(0));
      expect(modified.facilityAc, isFalse);
      expect(modified.id, equals(original.id));
      expect(modified.pricePerMonth, equals(original.pricePerMonth));
      expect(modified.facilityWifi, isTrue);
    });

    test('kesetaraan operator == dan hashCode membandingkan isi nilai objek', () {
      final kos1 = Kos.fromJson(sampleJson);
      final kos2 = Kos.fromJson(sampleJson);
      final kos3 = kos1.copyWith(name: 'Kos Beda');

      expect(kos1, equals(kos2));
      expect(kos1.hashCode, equals(kos2.hashCode));
      expect(kos1 == kos3, isFalse);
    });
  });
}
