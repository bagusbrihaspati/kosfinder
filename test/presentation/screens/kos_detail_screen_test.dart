import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/presentation/screens/kos_detail_screen.dart';
import 'package:kosfinder/presentation/widgets/facility_item_widget.dart';

void main() {
  final kosLengkapTersedia = Kos(
    id: 'k01',
    ownerId: 'owner01',
    name: 'Kos Putri Melati Eksklusif',
    type: 'putri',
    pricePerMonth: 1750000,
    availableRooms: 3,
    area: 'Pogung Baru',
    address: 'Jl. Pogung Baru Blok F No. 12',
    description: 'Kos putri nyaman, bersih, dekat dengan kampus dan minimarket.',
    contactNumber: '081234567890',
    facilityWifi: true,
    facilityAc: true,
    facilityInsideBathroom: true,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  final kosPenuhSebagianFasilitas = Kos(
    id: 'k02',
    ownerId: 'owner02',
    name: 'Kos Putra Barokah',
    type: 'putra',
    pricePerMonth: 950000,
    availableRooms: 0,
    area: 'Pogung Kidul',
    address: 'Jl. Kaliurang KM 5 Gang Wuni',
    description: null,
    contactNumber: '+628987654321',
    facilityWifi: true,
    facilityAc: false,
    facilityInsideBathroom: false,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  Widget buildTestableScreen(Kos kos) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: KosDetailScreen(kos: kos),
    );
  }

  group('T11: Widget Tests - FacilityItemWidget', () {
    testWidgets('menampilkan fasilitas aktif (isAvailable == true)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: FacilityItemWidget(
              icon: Icons.wifi,
              label: 'Wi-Fi',
              isAvailable: true,
            ),
          ),
        ),
      );

      expect(find.text('Wi-Fi'), findsOneWidget);
      expect(find.byIcon(Icons.wifi), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.cancel_outlined), findsNothing);
    });

    testWidgets('menampilkan fasilitas tidak aktif (isAvailable == false)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: FacilityItemWidget(
              icon: Icons.ac_unit,
              label: 'AC',
              isAvailable: false,
            ),
          ),
        ),
      );

      expect(find.text('AC'), findsOneWidget);
      expect(find.byIcon(Icons.ac_unit), findsOneWidget);
      expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    });
  });

  group('T11: Widget Tests - KosDetailScreen (US01-AC2, NFR-3)', () {
    testWidgets('menampilkan seluruh informasi kos lengkap saat kamar tersedia',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen(kosLengkapTersedia));

      // Header AppBar
      expect(find.text('Detail Kos'), findsOneWidget);

      // Nama Kos
      expect(find.byKey(const Key('detail_kos_name')), findsOneWidget);
      expect(find.text('Kos Putri Melati Eksklusif'), findsOneWidget);

      // Tipe Kos
      expect(find.byKey(const Key('detail_badge_type')), findsOneWidget);
      expect(find.text('Putri'), findsOneWidget);

      // Badge Ketersediaan Kamar
      expect(
          find.byKey(const Key('detail_badge_available_rooms')), findsOneWidget);
      expect(find.text('3 kamar tersedia'), findsOneWidget);
      expect(find.byKey(const Key('detail_badge_penuh')), findsNothing);

      // Area & Alamat Lengkap
      expect(find.byKey(const Key('detail_kos_area')), findsOneWidget);
      expect(find.text('Pogung Baru'), findsOneWidget);
      expect(find.byKey(const Key('detail_kos_address')), findsOneWidget);
      expect(find.text('Jl. Pogung Baru Blok F No. 12'), findsOneWidget);

      // Harga Format Rupiah
      expect(find.byKey(const Key('detail_kos_price')), findsOneWidget);
      expect(find.text('Rp1.750.000'), findsOneWidget);
      expect(find.text(' / bulan'), findsOneWidget);

      // Deskripsi
      expect(find.byKey(const Key('detail_kos_description')), findsOneWidget);
      expect(
        find.text('Kos putri nyaman, bersih, dekat dengan kampus dan minimarket.'),
        findsOneWidget,
      );

      // 5 Fasilitas
      expect(find.byType(FacilityItemWidget), findsNWidgets(5));
      expect(find.byKey(const Key('detail_facility_wifi')), findsOneWidget);
      expect(find.byKey(const Key('detail_facility_ac')), findsOneWidget);
      expect(find.byKey(const Key('detail_facility_inside_bathroom')),
          findsOneWidget);
      expect(find.byKey(const Key('detail_facility_bed')), findsOneWidget);
      expect(find.byKey(const Key('detail_facility_motorcycle_parking')),
          findsOneWidget);

      // Seluruh 5 fasilitas kosLengkapTersedia aktif
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(5));
      expect(find.byIcon(Icons.cancel_outlined), findsNothing);

      // Kontak Pemilik (SelectableText - NFR-3)
      final selectableFinder =
          find.byKey(const Key('detail_kos_contact_selectable'));
      expect(selectableFinder, findsOneWidget);
      final selectableWidget = tester.widget<SelectableText>(selectableFinder);
      expect(selectableWidget.data, equals('081234567890'));
    });

    testWidgets(
        'menampilkan status "Penuh", fallback deskripsi kosong, dan penanda fasilitas tidak aktif',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen(kosPenuhSebagianFasilitas));

      // Nama Kos & Tipe
      expect(find.text('Kos Putra Barokah'), findsOneWidget);
      expect(find.text('Putra'), findsOneWidget);

      // Status "Penuh" muncul dan ketersediaan kamar tidak tampil
      expect(find.byKey(const Key('detail_badge_penuh')), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
      expect(find.textContaining('kamar tersedia'), findsNothing);

      // Harga
      expect(find.text('Rp950.000'), findsOneWidget);

      // Fallback deskripsi kosong
      expect(find.text('Tidak ada deskripsi.'), findsOneWidget);

      // Fasilitas aktif dan tidak aktif
      // Wifi, Bed, MotorcycleParking = 3 aktif
      // AC, InsideBathroom = 2 tidak aktif
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
      expect(find.byIcon(Icons.cancel_outlined), findsNWidgets(2));

      // Kontak Pemilik berupa SelectableText (+628987654321)
      final selectableFinder =
          find.byKey(const Key('detail_kos_contact_selectable'));
      expect(selectableFinder, findsOneWidget);
      final selectableWidget = tester.widget<SelectableText>(selectableFinder);
      expect(selectableWidget.data, equals('+628987654321'));
    });
  });
}
