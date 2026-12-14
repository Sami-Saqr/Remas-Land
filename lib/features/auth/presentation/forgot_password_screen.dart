import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';

/// Step 1 of Forgot Password: enter email or phone number to receive a reset code.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    this.initialChannel = OtpChannel.email,
    super.key,
  });

  final OtpChannel initialChannel;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();

  bool get _isPhone => widget.initialChannel == OtpChannel.phone;

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final contact = _contactController.text.trim();

    context.push(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: contact,
        channel: widget.initialChannel,
        nextRoute: AppConstants.routeResetPassword,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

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
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.lg,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthBrandHeader(
                          title: strings.freshnessStartWithYou,
                          subtitle: _isPhone
                              ? strings.enterPhoneToReset
                              : strings.enterEmailToReset,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        AuthTextField(
                          controller: _contactController,
                          hint: _isPhone
                              ? strings.phoneNumberLabel
                              : strings.enterYourEmailHint,
                          iconAsset: _isPhone
                              ? AppAssets.authPhone
                              : AppAssets.authMail,
                          keyboardType: _isPhone
                              ? TextInputType.phone
                              : TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return _isPhone
                                  ? strings.pleaseEnterPhoneNumber
                                  : strings.pleaseEnterEmail;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        AuthPrimaryButton(
                          label: strings.sendVerificationCodeButton,
                          onPressed: _sendCode,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
