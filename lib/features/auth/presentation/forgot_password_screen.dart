import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

/// Step 1 of Forgot Password: enter email or phone number to receive a reset code.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final contact = _contactController.text.trim();
    final isPhone = !contact.contains('@');

    context.push(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: contact,
        channel: isPhone ? OtpChannel.phone : OtpChannel.email,
        nextRoute: AppConstants.routeResetPassword,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(title: Text(strings.forgotPasswordTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthBrandHeader(mascotSize: 112, logoHeight: 72),
                const SizedBox(height: AppSpacing.lg),
                CircleAvatar(
                  radius: AppSpacing.avatarRadiusHero,
                  backgroundColor: colors.surfaceTintStrong,
                  child: Icon(
                    Icons.lock_reset_rounded,
                    size: AppSpacing.avatarRadiusHero,
                    color: colors.accentPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  strings.resetYourPasswordTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  strings.forgotPasswordInstruction,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.emailOrPhoneHint,
                    filled: true,
                    fillColor: colors.surfaceTint,
                    border: const OutlineInputBorder(
                      borderRadius: AppRadii.radiusMd,
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.contact_mail_outlined),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.pleaseEnterEmailOrPhone
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: AppSpacing.buttonHeightPrimary,
                  child: ElevatedButton(
                    onPressed: _sendCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: AppColors.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.radiusButton,
                      ),
                    ),
                    child: Text(
                      strings.sendCodeButton,
                      style: AppTypography.primaryButton,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
