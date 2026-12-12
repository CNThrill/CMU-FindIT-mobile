import 'package:flutter/material.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService().initialize(
    supabaseUrl: 'https://YOUR_SUPABASE_PROJECT.supabase.co',
    supabaseAnonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(const CMUFindItAdminApp());
}

class CMUFindItAdminApp extends StatelessWidget {
  const CMUFindItAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CMU FindIt Admin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(
        nextBuilder: (_) => const AdminLoginScreen(),
      ),
    );
  }
}
