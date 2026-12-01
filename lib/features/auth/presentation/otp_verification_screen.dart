import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

enum OtpChannel { email, phone }

class OtpVerificationArgs {
  const OtpVerificationArgs({
    required this.target,
    required this.channel,
    this.nextRoute = AppConstants.routeHome,
    this.replaceStackOnVerify = false,
    this.popWithResult = false,
  });

  final String target;
  final OtpChannel channel;
  final String nextRoute;
  final bool replaceStackOnVerify;
  final bool popWithResult;
}

/// OTP verification screen for email/phone signup, password reset, and phone updates.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({this.args, super.key});

  final OtpVerificationArgs? args;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _controllers.map((c) => c.text.trim()).join();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 4-digit verification code.'),
        ),
      );
      return;
    }

    final args = widget.args;
    if (args != null && args.popWithResult) {
      context.pop(true);
      return;
    }
    final nextRoute = args?.nextRoute ?? AppConstants.routeHome;
    if (nextRoute == AppConstants.routeHome) {
      await ref.read(prefsServiceProvider).setLoggedIn(true);
    }
    if (!mounted) return;
    if (args?.replaceStackOnVerify ?? false) {
      context.go(nextRoute);
    } else {
      await context.push(nextRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final isPhone = args?.channel == OtpChannel.phone;
    final target =
        args?.target ?? (isPhone ? '+20 100 000 0000' : 'user@remasland.com');

    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthBrandHeader(mascotSize: 108, logoHeight: 70),
              const SizedBox(height: AppSpacing.lg),
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.surfaceTintStrong,
                child: Icon(
                  isPhone ? Icons.sms_outlined : Icons.mark_email_read_outlined,
                  size: 36,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                isPhone ? 'Verify Phone Number' : 'Verify Email Address',
                textAlign: TextAlign.center,
                style: AppTypography.pageTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isPhone
                    ? 'We sent a 4-digit SMS verification code to $target'
                    : 'We sent a 4-digit verification code to your email $target',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  return SizedBox(
                    width: 60,
                    height: 64,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: AppTypography.pageTitle.copyWith(fontSize: 22),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surfaceTint,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.radiusMd,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadii.radiusMd,
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 3) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'VERIFY CODE',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isPhone
                            ? 'Verification SMS resent to $target'
                            : 'Verification email resent to $target',
                      ),
                    ),
                  );
                },
                child: Text(
                  'Resend Code',
                  style: AppTypography.bodySemiBold.copyWith(
                    color: AppColors.primary,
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
