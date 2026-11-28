import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/theme/app_theme.dart';
import 'package:kosfinder/presentation/screens/about_screen.dart';

void main() {
  Widget buildTestableWidget() {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: const AboutScreen(),
    );
  }

  group('AboutScreen Widget Tests', () {
    testWidgets('menampilkan judul halaman di AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget());

      expect(find.text('Tentang Aplikasi'), findsOneWidget);
    });

    testWidgets('menampilkan nama aplikasi dan versi dengan benar', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget());

      expect(find.text('KosFinder'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
      expect(find.text('Versi Aplikasi'), findsOneWidget);
    });

    testWidgets('menampilkan identitas pengembang (NIM dan Nama) sesuai AGENTS.md', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget());

      // Verifikasi Nama Pengembang
      expect(find.text('I Ketut Bagus Brihaspati'), findsOneWidget);
      expect(find.text('Nama Pengembang'), findsOneWidget);

      // Verifikasi NIM Pengembang
      expect(find.text('2415051090'), findsOneWidget);
      expect(find.text('NIM'), findsOneWidget);
    });

    testWidgets('menampilkan deskripsi singkat aplikasi KosFinder', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget());

      expect(
        find.textContaining('KosFinder adalah aplikasi pencarian dan penyewaan kos berbasis mobile'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan ikon pengembang dan ikon aplikasi', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestableWidget());

      expect(find.byIcon(Icons.home_work_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byIcon(Icons.badge_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });
  });
}
