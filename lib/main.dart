import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/kos_repository.dart';
import 'presentation/screens/about_screen.dart';
import 'presentation/screens/kos_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const KosFinderApp());
}

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  final KosRepository? kosRepository;

  const KosFinderApp({super.key, this.kosRepository});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<KosRepository>(
          create: (_) => kosRepository ?? KosRepository(),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => KosListScreen(kosRepository: kosRepository),
          '/about': (context) => const AboutScreen(),
        },
      ),
    );
  }
}

/// Alias untuk backward compatibility.
typedef MyApp = KosFinderApp;
