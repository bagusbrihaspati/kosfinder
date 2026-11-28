import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/kos_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/kos_list_provider.dart';
import 'presentation/providers/owner_kos_provider.dart';
import 'presentation/screens/about_screen.dart';
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/kos_list_screen.dart';
import 'presentation/screens/owner_kos_list_screen.dart';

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
  final AuthRepository? authRepository;
  final AuthProvider? authProvider;

  const KosFinderApp({
    super.key,
    this.kosRepository,
    this.authRepository,
    this.authProvider,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveKosRepo = kosRepository ?? KosRepository();
    final effectiveAuthRepo = authRepository ?? AuthRepository();

    return MultiProvider(
      providers: [
        Provider<KosRepository>.value(
          value: effectiveKosRepo,
        ),
        Provider<AuthRepository>.value(
          value: effectiveAuthRepo,
        ),
        if (authProvider != null)
          ChangeNotifierProvider<AuthProvider>.value(
            value: authProvider!,
          )
        else
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(authRepository: effectiveAuthRepo),
          ),
        ChangeNotifierProvider<OwnerKosProvider>(
          create: (_) => OwnerKosProvider(repository: effectiveKosRepo),
        ),
        ChangeNotifierProvider<KosListProvider>(
          create: (_) => KosListProvider(repository: effectiveKosRepo),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => KosListScreen(kosRepository: effectiveKosRepo),
          '/about': (context) => const AboutScreen(),
          '/auth': (context) => const AuthScreen(),
          '/owner-kos': (context) => const OwnerKosListScreen(),
        },
      ),
    );
  }
}

/// Alias untuk backward compatibility.
typedef MyApp = KosFinderApp;
