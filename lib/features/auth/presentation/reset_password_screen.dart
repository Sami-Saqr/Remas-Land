import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

/// Step 3 of Forgot Password: set and confirm a new password, then return to Login.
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

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.strings.passwordUpdatedNotice),
      ),
    );
    context.go(AppConstants.routeLogin);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.newPasswordTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthBrandHeader(mascotSize: 108, logoHeight: 70),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  strings.createNewPasswordHeading,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  strings.createNewPasswordInstruction,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                TextFormField(
                  controller: _newPasswordController,
                  obscureText: _obscureNew,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.newPasswordHint,
                    filled: true,
                    fillColor: colors.surfaceTint,
                    border: const OutlineInputBorder(
                      borderRadius: AppRadii.radiusMd,
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureNew
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureNew = !_obscureNew),
                    ),
                  ),
                  validator: (value) =>
                      (value == null ||
                              value.length < AppConstants.minPasswordLength)
                          ? strings.passwordMinLengthError
                          : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.confirmNewPasswordHint,
                    filled: true,
                    fillColor: colors.surfaceTint,
                    border: const OutlineInputBorder(
                      borderRadius: AppRadii.radiusMd,
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: (value) {
                    if (value != _newPasswordController.text) {
                      return strings.passwordsDoNotMatch;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  height: AppSpacing.buttonHeightPrimary,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: AppColors.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.radiusButton,
                      ),
                    ),
                    child: Text(
                      strings.updatePasswordButton,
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
