import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
}

/// Three-step onboarding walkthrough shown to first-time users before Login.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onPrimaryTap(int slideCount) async {
    if (_currentPage < slideCount - 1) {
      await _pageController.nextPage(
        duration: AppConstants.bannerTransitionDuration,
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await context.read<PrefsService>().setHasSeenOnboarding(true);
    if (mounted) {
      context.go(AppConstants.routeLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    final slides = <_OnboardingSlideData>[
      _OnboardingSlideData(
        imageAsset: AppAssets.onboarding1,
        title: strings.onboardingTitle1,
        subtitle: strings.onboardingSubtitle1,
      ),
      _OnboardingSlideData(
        imageAsset: AppAssets.onboarding2,
        title: strings.onboardingTitle2,
        subtitle: strings.onboardingSubtitle2,
      ),
      _OnboardingSlideData(
        imageAsset: AppAssets.onboarding3,
        title: strings.onboardingTitle3,
        subtitle: strings.onboardingSubtitle3,
      ),
    ];

    final isLast = _currentPage == slides.length - 1;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _OnboardingSlide(
                  slide: slides[index],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.md,
                AppSpacing.xxl,
                AppSpacing.xxxl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AuthPrimaryButton(
                    label: isLast ? strings.startNowButton : strings.nextButton,
                    onPressed: () => _onPrimaryTap(slides.length),
                  ),
                  const SizedBox(height: AppSpacing.onboardingSectionGap),
                  _OnboardingPageDots(
                    count: slides.length,
                    currentIndex: _currentPage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.slide});

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxImageSize = (constraints.maxHeight * 0.56).clamp(180.0, 342.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: maxImageSize,
                height: maxImageSize,
                child: Image.asset(
                  slide.imageAsset,
                  cacheWidth: 680,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: AppSpacing.onboardingSectionGap),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: AppTypography.cardTitle.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 20 / 16,
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                slide.subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.authInput.copyWith(
                  color: colors.inkPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingPageDots extends StatelessWidget {
  const _OnboardingPageDots({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return Padding(
          padding: EdgeInsetsDirectional.only(
            end: index == count - 1 ? AppSpacing.none : AppSpacing.xs,
          ),
          child: AnimatedContainer(
            duration: AppConstants.indicatorAnimationDuration,
            curve: Curves.easeOutCubic,
            width: isActive ? AppSpacing.xxl : AppSpacing.sm,
            height: isActive ? AppSpacing.sm : 5,
            decoration: BoxDecoration(
              color: isActive ? colors.authPrimary : colors.authDotInactive,
              borderRadius: AppRadii.radiusAuthButton,
            ),
          ),
        );
      }),
    );
  }
}
