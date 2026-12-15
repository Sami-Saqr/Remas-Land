# Session Handover

## Current Milestone
Poppins Typography + Figma Onboarding & Auth Screens Redesign (Complete)

## Done
- **Poppins Font Family**: Bundled `Poppins` (`Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`) in `assets/fonts/` and `pubspec.yaml`; updated `AppTypography` and `AppTheme` (`light` & `dark`) to use `Poppins` primary with `Cairo` fallback for Arabic.
- **Onboarding (3 Slides)**: Implemented `OnboardingScreen` (`lib/features/onboarding/presentation/onboarding_screen.dart`) with Figma illustrations, pill CTAs (`Next` / `Start Now`), animated dots, `PrefsService.hasSeenOnboarding`, and Splash -> Onboarding -> Login routing in `AppRouter`.
- **Auth & Password Screens**: Updated `AuthBrandHeader`, `LoginScreen` (Mail/Phone tabs), `RegisterScreen` (4 inputs + confirm password), `ForgotPasswordScreen` (Email & Phone variants), `OtpVerificationScreen` (6-digit boxes + `0:59` resend timer), and `ResetPasswordScreen` (live 5-rule checklist) matching Figma tokens/assets and Light/Dark/EN/AR modes.
- **Home Top Deal Banner Carousel**: Redesigned `HomeCoverCarousel` (`lib/features/home/presentation/widgets/home_cover_carousel_widget.dart`) to match Figma node `56:961` with diagonal-split Green/Blue/Red cards, floating cheese tub products, tilted Remas logo, cow mascot, underline swoosh, `Buy Now` pill CTA, and pill dots.
- **Verification**: Updated `test/widget_test.dart` and added `test/features/auth/auth_and_onboarding_test.dart`; verified with `flutter analyze` and `flutter test`.

## In Progress
- None.

## Decisions
- Added `Cairo` in `fontFamilyFallback` on `AppTypography` and `ThemeData` so Arabic glyphs render cleanly alongside `Poppins` without adding external pubspec packages.
- Passed `OtpChannel` from `LoginScreen` to `ForgotPasswordScreen` via `GoRouter` `extra` to switch between Email and Phone password-reset confirmation screens.
