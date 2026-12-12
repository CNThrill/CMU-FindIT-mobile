import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_logo.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  final Duration delay;
  final WidgetBuilder? nextBuilder;

  const SplashScreen({
    super.key,
    this.delay = const Duration(milliseconds: 1400),
    this.nextBuilder,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    Future.delayed(widget.delay, () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: widget.nextBuilder ?? (_) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: const CmuFindItLogo(height: 110, stacked: true),
          ),
        ),
      ),
    );
  }
}
