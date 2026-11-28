import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/config/app_config.dart';
import 'package:kosfinder/core/theme/app_theme.dart';

void main() {
  group('AppConfig', () {
    test('membaca konstanta String.fromEnvironment dengan benar', () {
      expect(AppConfig.supabaseUrl, isA<String>());
      expect(AppConfig.supabaseAnonKey, isA<String>());
    });

    test('isConfigured memeriksa keberadaan supabaseUrl dan supabaseAnonKey', () {
      final expected =
          AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty;
      expect(AppConfig.isConfigured, equals(expected));
    });
  });

  group('AppTheme', () {
    test('lightTheme mengonfigurasi Material 3 dan warna dasar dengan benar', () {
      final theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, equals(AppTheme.primaryColor));
      expect(theme.appBarTheme.centerTitle, isTrue);
    });
  });
}
