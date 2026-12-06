import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/storage/prefs_service.dart';


/// Animated Splash screen: logo descends from top while mascot rises from bottom.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _logoSlideAnimation;
  late final Animation<Offset> _mascotSlideAnimation;
  late final Animation<double> _mascotScaleAnimation;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: AppSpacing.splashMilliseconds),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(AppSpacing.zero, 0.75, curve: Curves.easeOutCubic),
    );
    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.85),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _mascotSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.85),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 1.0, curve: Curves.easeOutBack),
      ),
    );
    _mascotScaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 1.0, curve: Curves.easeOutBack),
      ),
    );
    _controller.forward();

    _navTimer = Timer(const Duration(milliseconds: 2300), () {
      if (mounted) {
        final isLoggedIn = ref.read(prefsServiceProvider).isLoggedIn();
        context.go(
          isLoggedIn ? AppConstants.routeHome : AppConstants.routeLogin,
        );
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceTintStrong,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _logoSlideAnimation,
                  child: Image.asset(
                    AppAssets.remasLogoAr,
                    width: 280,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _mascotSlideAnimation,
                  child: ScaleTransition(
                    scale: _mascotScaleAnimation,
                    child: Image.asset(
                      AppAssets.cowMascot,
                      height: 230,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
