import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import 'data/app_data.dart';
import 'services/api_service.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppData.loadData();

  runApp(const FitLifeApp());
}

class FitLifeApp extends StatefulWidget {
  const FitLifeApp({super.key});

  @override
  State<FitLifeApp> createState() => _FitLifeAppState();
}

class _FitLifeAppState extends State<FitLifeApp> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    listenForPaymentSuccess();
  }

  void listenForPaymentSuccess() {
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
      if (uri.scheme == 'fitlife' && uri.host == 'payment-success') {
        final isPremium = await ApiService.checkPremiumStatus(AppData.userId);

        if (isPremium) {
          AppData.isPremium = true;
          await AppData.saveData();

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Premium activated successfully'),
            ),
          );

          setState(() {});
        }
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitLife',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F5FF),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          primary: const Color(0xFF7C3AED),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F5FF),
          elevation: 0,
          centerTitle: false,
          foregroundColor: Colors.black,
        ),

        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),

        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: const Color(0xFF7C3AED).withValues(alpha: 0.12),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: AppData.hasProfile ? const MainNavigation() : const WelcomeScreen(),
    );
  }
}