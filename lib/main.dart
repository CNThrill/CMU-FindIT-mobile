import 'package:flutter/material.dart';
import 'services/supabase_service.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService().initialize(
    supabaseUrl: 'https://ypfgnlupbebtzzdrcnov.supabase.co',
    supabaseAnonKey: 'sb_publishable_EnryQ8fcPQBLxgodset73w_XqeTFIIV',
  );

  runApp(const CMUFindItApp());
}

class CMUFindItApp extends StatelessWidget {
  const CMUFindItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CMU FindIt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
