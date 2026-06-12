import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: _SplashBody(),
    );
  }
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    // main splash animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // fade animation
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    // logo scale animation
    _scale = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    // slide up animation
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    _goNext();
  }

  // navigate user after splash delay
  Future<void> _goNext() async {
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    String nextRoute = AppRoutes.auth;

    // auto navigate based on logged in role
    if (user != null) {
      if (user.role == 'consumer') {
        nextRoute = AppRoutes.consumerNav;
      } else if (user.role == 'provider') {
        nextRoute = AppRoutes.providerDashboard;
      } else if (user.role == 'admin') {
        nextRoute = AppRoutes.adminDashboard;
      }
    }

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // premium gradient background
        const _PremiumBackground(),

        SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: ScaleTransition(
                  scale: _scale,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NewLogoMark(),

                      SizedBox(height: 26),

                      Text(
                        'FRESH DEALS. LESS WASTE.',
                        style: TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.25,
                        ),
                      ),

                      SizedBox(height: 38),

                      // animated loading indicator
                      _LoadingPill(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // bottom slogan
        const Positioned(
          bottom: 38,
          left: 0,
          right: 0,
          child: _BottomCaption(),
        ),
      ],
    );
  }
}

class _NewLogoMark extends StatelessWidget {
  const _NewLogoMark();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // blurred glow behind logo
        ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: 28,
            sigmaY: 28,
          ),
          child: Opacity(
            opacity: 0.32,
            child: Image.asset(
              'assets/images/relooplogover1.PNG',
              width: 250,
              fit: BoxFit.contain,
            ),
          ),
        ),

        // main logo
        Container(
          width: 260,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.ecoLime.withValues(alpha: 0.14),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/relooplogover1.PNG',
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}

class _PremiumBackground extends StatelessWidget {
  const _PremiumBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // main dark green gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF012E14),
                Color(0xFF034A22),
                Color(0xFF012A12),
              ],
            ),
          ),
        ),

        // soft radial glow overlay
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.08,
              colors: [
                AppColors.ecoLime.withValues(alpha: 0.18),
                AppColors.transparent,
              ],
            ),
          ),
        ),

        // decorative glowing circles
        const Positioned(
          top: -110,
          left: -90,
          child: _GlowCircle(size: 290),
        ),

        const Positioned(
          bottom: -110,
          right: -90,
          child: _GlowCircle(size: 310),
        ),

        // background decorative icons
        Positioned(
          top: 95,
          right: 26,
          child: Icon(
            Icons.eco_outlined,
            size: 94,
            color: AppColors.white.withValues(alpha: 0.055),
          ),
        ),

        Positioned(
          bottom: 150,
          left: 24,
          child: Icon(
            Icons.recycling_rounded,
            size: 92,
            color: AppColors.white.withValues(alpha: 0.05),
          ),
        ),

        Positioned(
          bottom: 84,
          right: 38,
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: AppColors.white.withValues(alpha: 0.04),
          ),
        ),
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;

  const _GlowCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.white.withValues(alpha: 0.18),
            AppColors.white.withValues(alpha: 0.045),
            AppColors.transparent,
          ],
        ),
      ),
    );
  }
}

class _LoadingPill extends StatelessWidget {
  const _LoadingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 7,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.18, end: 1),
          duration: const Duration(milliseconds: 3400),
          curve: Curves.easeInOutCubic,
          builder: (context, value, child) {
            return FractionallySizedBox(
              widthFactor: value,
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.creamSoft,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: AppColors.creamSoft.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomCaption extends StatelessWidget {
  const _BottomCaption();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Save food • Save money • Reduce waste',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.creamSoft.withValues(alpha: 0.72),
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.25,
      ),
    );
  }
}