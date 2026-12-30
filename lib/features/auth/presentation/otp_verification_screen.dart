import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:remas_land/features/auth/presentation/widgets/otp_digit_box_widget.dart';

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

/// 6-digit OTP verification screen matching Figma email/phone confirmation flow.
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

  Timer? _countdownTimer;
  int _secondsRemaining = AppConstants.otpResendSeconds;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() => _secondsRemaining = AppConstants.otpResendSeconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  String get _currentCode =>
      _controllers.map((controller) => controller.text.trim()).join();

  Future<void> _verify() async {
    if (_isVerifying) return;
    final code = _currentCode;
    if (code.length < AppConstants.otpDigitCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.enterSixDigitCodeError)),
      );
      return;
    }

    _isVerifying = true;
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
      _isVerifying = false;
    }
  }

  void _handleDigitChange(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (
        var i = 0;
        i < digits.length && index + i < _controllers.length;
        i++
      ) {
        _controllers[index + i].text = digits[i];
      }
      final nextIndex = (index + digits.length).clamp(
        0,
        AppConstants.otpDigitCount - 1,
      );
      _focusNodes[nextIndex].requestFocus();
    } else if (digits.isNotEmpty) {
      _controllers[index].text = digits;
      if (index < AppConstants.otpDigitCount - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});
    if (_currentCode.length == AppConstants.otpDigitCount) {
      _verify();
    }
  }

  void _resendCode(bool isPhone, String target) {
    if (_secondsRemaining > 0) return;
    _startCountdown();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isPhone
              ? context.strings.otpResentSms(target)
              : context.strings.otpResentEmail(target),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final args = widget.args;
    final isPhone = args?.channel == OtpChannel.phone;
    final target =
        args?.target ??
        (isPhone
            ? AppStrings.defaultSamplePhone
            : AppStrings.defaultSampleEmail);

    final timerActive = _secondsRemaining > 0;
    final formattedTimer = '0:${_secondsRemaining.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(start: AppSpacing.sm),
              child: AuthBackButton(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthBrandHeader(
                      title: isPhone
                          ? strings.confirmYourPhoneTitle
                          : strings.confirmYourEmailTitle,
                      subtitle: isPhone
                          ? strings.sentCodeToPhoneSubtitle
                          : strings.sentCodeToEmailSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          AppConstants.otpDigitCount,
                          (index) => OtpDigitBox(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            autofocus: index == 0,
                            onChanged: (val) => _handleDigitChange(index, val),
                            onSubmitted: (_) => _verify(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    InkWell(
                      onTap: timerActive
                          ? null
                          : () => _resendCode(isPhone, target),
                      borderRadius: AppRadii.radiusAuthButton,
                      child: AnimatedContainer(
                        duration: AppConstants.chipAnimationDuration,
                        height: AppSpacing.authButtonHeight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: timerActive
                              ? colors.authSocialBorder
                              : colors.authPrimary,
                          borderRadius: AppRadii.radiusAuthButton,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              AppAssets.authClock,
                              width: AppSpacing.authIconSize,
                              height: AppSpacing.authIconSize,
                              colorFilter: ColorFilter.mode(
                                timerActive
                                    ? colors.authInputText
                                    : AppColors.onPrimary,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: timerActive
                                    ? Text.rich(
                                        TextSpan(
                                          text: '${strings.resendCodeAfter} ',
                                          style: AppTypography.authButton
                                              .copyWith(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w400,
                                                color: colors.authInputText,
                                              ),
                                          children: [
                                            TextSpan(
                                              text: formattedTimer,
                                              style: AppTypography.authButton
                                                  .copyWith(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w400,
                                                    color: colors.authLink,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Text(
                                        strings.resendCodeButton,
                                        style: AppTypography.authButton,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
