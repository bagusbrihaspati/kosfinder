import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/core/utils/currency_formatter.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/presentation/widgets/kos_card.dart';

void main() {
  group('CurrencyFormatter Tests', () {
    test('memformat angka jutaan ke Rupiah dengan pemisah ribuan titik', () {
      expect(CurrencyFormatter.formatRupiah(1500000), 'Rp1.500.000');
      expect(CurrencyFormatter.formatRupiah(1200000), 'Rp1.200.000');
    });

    test('memformat batas bawah dan atas harga sesuai batasan PRD', () {
      expect(CurrencyFormatter.formatRupiah(100000), 'Rp100.000');
      expect(CurrencyFormatter.formatRupiah(50000000), 'Rp50.000.000');
    });

    test('memformat angka 0', () {
      expect(CurrencyFormatter.formatRupiah(0), 'Rp0');
    });
  });

  group('KosCard Widget Tests', () {
    Widget buildTestableWidget({
      required Kos kos,
      VoidCallback? onTap,
    }) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: KosCard(
            kos: kos,
            onTap: onTap,
          ),
        ),
      );
    }

    final kosTersedia = Kos(
      id: 'k01',
      ownerId: 'owner01',
      name: 'Kos Putri Melati',
      type: 'putri',
      pricePerMonth: 1500000,
      availableRooms: 3,
      area: 'Pogung Baru',
      address: 'Jl. Pogung Baru No. 12',
      contactNumber: '081234567890',
      facilityWifi: true,
      facilityAc: true,
    );

    final kosPenuh = Kos(
      id: 'k02',
      ownerId: 'owner02',
      name: 'Kos Putra Mahasiswa',
      type: 'putra',
      pricePerMonth: 900000,
      availableRooms: 0,
      area: 'Sleman',
      address: 'Jl. Kaliurang KM 5',
      contactNumber: '081234567891',
    );

    final kosCampur = Kos(
      id: 'k03',
      ownerId: 'owner03',
      name: 'Kos Campur Eksklusif',
      type: 'campur',
      pricePerMonth: 2500000,
      availableRooms: 1,
      area: 'Gejayan',
      address: 'Jl. Affandi No. 8',
      contactNumber: '081234567892',
    );

    testWidgets('menampilkan ringkasan data kos normal (kamar > 0) dengan benar',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget(kos: kosTersedia));

      // Nama kos
      expect(find.text('Kos Putri Melati'), findsOneWidget);

      // Tipe kos (kapitalisasi)
      expect(find.text('Putri'), findsOneWidget);

      // Area kos
      expect(find.text('Pogung Baru'), findsOneWidget);
      expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);

      // Format harga Rupiah
      expect(find.text('Rp1.500.000'), findsOneWidget);
      expect(find.text(' / bulan'), findsOneWidget);

      // Badge kamar tersedia (bukan Penuh)
      expect(find.text('3 kamar tersedia'), findsOneWidget);
      expect(find.text('Penuh'), findsNothing);
    });

    testWidgets('menampilkan badge status "Penuh" jika availableRooms == 0',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget(kos: kosPenuh));

      // Nama kos
      expect(find.text('Kos Putra Mahasiswa'), findsOneWidget);

      // Tipe kos
      expect(find.text('Putra'), findsOneWidget);

      // Area kos
      expect(find.text('Sleman'), findsOneWidget);

      // Format harga Rupiah
      expect(find.text('Rp900.000'), findsOneWidget);

      // Badge ketersediaan: harus menampilkan "Penuh" dan tidak menampilkan "kamar tersedia"
      expect(find.text('Penuh'), findsOneWidget);
      expect(find.textContaining('kamar tersedia'), findsNothing);
    });

    testWidgets('menampilkan badge status "Penuh" jika availableRooms negatif',
        (WidgetTester tester) async {
      final kosMinus = kosPenuh.copyWith(availableRooms: -1);
      await tester.pumpWidget(buildTestableWidget(kos: kosMinus));

      expect(find.text('Penuh'), findsOneWidget);
      expect(find.textContaining('kamar tersedia'), findsNothing);
    });

    testWidgets('menampilkan tipe campur dengan benar',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget(kos: kosCampur));

      expect(find.text('Kos Campur Eksklusif'), findsOneWidget);
      expect(find.text('Campur'), findsOneWidget);
      expect(find.text('1 kamar tersedia'), findsOneWidget);
      expect(find.text('Rp2.500.000'), findsOneWidget);
    });

    testWidgets('memanggil callback onTap ketika kartu ditekan',
        (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        buildTestableWidget(
          kos: kosTersedia,
          onTap: () {
            tapped = true;
          },
        ),
      );

      // Memastikan ikon panah navigasi tampil saat onTap tersedia
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);

      // Tap kartu
      await tester.tap(find.byType(KosCard));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('tidak menampilkan ikon panah navigasi jika onTap bernilai null',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget(kos: kosTersedia, onTap: null));

      expect(find.byIcon(Icons.arrow_forward_ios), findsNothing);
    });
  });
}
