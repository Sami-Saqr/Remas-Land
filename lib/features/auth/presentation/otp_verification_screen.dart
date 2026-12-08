import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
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
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({this.args, super.key});

  final OtpVerificationArgs? args;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    AppConstants.otpDigitCount,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    AppConstants.otpDigitCount,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _controllers.map((controller) => controller.text.trim()).join();
    if (code.length < AppConstants.otpDigitCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.strings.enterFourDigitCodeError),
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
      await context.read<AuthCubit>().signIn();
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
    final strings = context.strings;
    final colors = context.colors;
    final args = widget.args;
    final isPhone = args?.channel == OtpChannel.phone;
    final target = args?.target ??
        (isPhone
            ? AppStrings.defaultSamplePhone
            : AppStrings.defaultSampleEmail);

    return Scaffold(
      appBar: AppBar(title: Text(strings.verificationTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthBrandHeader(mascotSize: 108, logoHeight: 70),
              const SizedBox(height: AppSpacing.lg),
              CircleAvatar(
                radius: AppSpacing.avatarRadiusHero,
                backgroundColor: colors.surfaceTintStrong,
                child: Icon(
                  isPhone ? Icons.sms_outlined : Icons.mark_email_read_outlined,
                  size: AppSpacing.avatarRadiusHero,
                  color: colors.accentPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                isPhone ? strings.verifyPhoneTitle : strings.verifyEmailTitle,
                textAlign: TextAlign.center,
                style: AppTypography.pageTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isPhone
                    ? strings.otpSentSms(target)
                    : strings.otpSentEmail(target),
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(AppConstants.otpDigitCount, (index) {
                    return SizedBox(
                      width: AppSpacing.otpBoxWidth,
                      height: AppSpacing.otpBoxHeight,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: AppTypography.pageTitle.copyWith(
                          color: colors.inkPrimary,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: colors.surfaceTint,
                          border: const OutlineInputBorder(
                            borderRadius: AppRadii.radiusMd,
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: AppRadii.radiusMd,
                            borderSide: BorderSide(
                              color: colors.accentPrimary,
                              width: AppSpacing.xxs,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty &&
                              index < AppConstants.otpDigitCount - 1) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (value.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                height: AppSpacing.buttonHeightPrimary,
                child: ElevatedButton(
                  onPressed: _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.brandPrimary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadii.radiusButton,
                    ),
                  ),
                  child: Text(
                    strings.verifyCodeButton,
                    style: AppTypography.primaryButton,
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
                            ? strings.otpResentSms(target)
                            : strings.otpResentEmail(target),
                      ),
                    ),
                  );
                },
                child: Text(
                  strings.resendCodeButton,
                  style: AppTypography.bodySemiBold.copyWith(
                    color: colors.accentPrimary,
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
