import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';

/// Step 3 of Forgot Password: enter new password with live 5-rule validation checklist.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _hasSubmitted = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _hasMinLength =>
      _newPasswordController.text.length >= AppConstants.resetPasswordMinLength;
  bool get _hasUppercase =>
      RegExp(r'[A-Z]').hasMatch(_newPasswordController.text);
  bool get _hasLowercase =>
      RegExp(r'[a-z]').hasMatch(_newPasswordController.text);
  bool get _hasNumber =>
      RegExp(r'[0-9]').hasMatch(_newPasswordController.text);
  bool get _hasSpecialChar => RegExp(
        r'[!@#\$%^&*(),.?":{}|<>_\-+=/\\\[\]~`]',
      ).hasMatch(_newPasswordController.text);

  bool get _allRulesSatisfied =>
      _hasMinLength &&
      _hasUppercase &&
      _hasLowercase &&
      _hasNumber &&
      _hasSpecialChar;

  void _submit() {
    setState(() => _hasSubmitted = true);
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_allRulesSatisfied) {
      if (formValid && !_allRulesSatisfied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.strings.passwordRequirementsError)),
        );
      }
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.strings.passwordUpdatedNotice)),
    );
    context.go(AppConstants.routeLogin);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final hasTyped = _newPasswordController.text.isNotEmpty || _hasSubmitted;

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
                          subtitle: strings.enterYourNewPasswordSubtitle,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        AuthTextField(
                          controller: _newPasswordController,
                          hint: strings.yourPasswordHint,
                          iconAsset: AppAssets.authLock,
                          obscureText: _obscureNew,
                          onToggleObscure: () =>
                              setState(() => _obscureNew = !_obscureNew),
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {}),
                          validator: (value) => (value == null || value.isEmpty)
                              ? strings.pleaseEnterYourPassword
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AuthTextField(
                          controller: _confirmPasswordController,
                          hint: strings.confirmYourPasswordHint,
                          iconAsset: AppAssets.authLock,
                          obscureText: _obscureConfirm,
                          onToggleObscure: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value != _newPasswordController.text) {
                              return strings.passwordsDoNotMatch;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(
                          strings.passwordMustContainLabel,
                          style: AppTypography.authMicro.copyWith(
                            color: colors.authHeading,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _PasswordRuleItem(
                          label: strings.ruleEightChars,
                          satisfied: _hasMinLength,
                          showError: hasTyped && !_hasMinLength,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _PasswordRuleItem(
                          label: strings.ruleUppercase,
                          satisfied: _hasUppercase,
                          showError: hasTyped && !_hasUppercase,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _PasswordRuleItem(
                          label: strings.ruleLowercase,
                          satisfied: _hasLowercase,
                          showError: hasTyped && !_hasLowercase,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _PasswordRuleItem(
                          label: strings.ruleNumber,
                          satisfied: _hasNumber,
                          showError: hasTyped && !_hasNumber,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _PasswordRuleItem(
                          label: strings.ruleSpecialChar,
                          satisfied: _hasSpecialChar,
                          showError: hasTyped && !_hasSpecialChar,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        AuthPrimaryButton(
                          label: strings.changeYourPasswordButton,
                          onPressed: _submit,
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

class _PasswordRuleItem extends StatelessWidget {
  const _PasswordRuleItem({
    required this.label,
    required this.satisfied,
    required this.showError,
  });

  final String label;
  final bool satisfied;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final String iconAsset;
    if (satisfied) {
      iconAsset = AppAssets.authCheckChecked;
    } else if (showError) {
      iconAsset = AppAssets.authCheckError;
    } else {
      iconAsset = AppAssets.authCheckUnchecked;
    }

    return Row(
      children: [
        SvgPicture.asset(
          iconAsset,
          width: AppSpacing.authCheckboxSize,
          height: AppSpacing.authCheckboxSize,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.authMicro.copyWith(
            color: colors.authHeading,
          ),
        ),
      ],
    );
  }
}
