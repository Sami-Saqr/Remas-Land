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

/// Login screen matching Figma authentication layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _completeSignIn() async {
    await context.read<AuthCubit>().signIn();
    if (mounted) {
      context.go(AppConstants.routeHome);
    }
  }

  Future<void> _signIn() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _completeSignIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.sm),
                const AuthBrandHeader(mascotSize: 140, logoHeight: 88),
                const SizedBox(height: AppSpacing.md),
                Text(
                  strings.welcomeBack,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle.copyWith(
                    color: colors.accentPrimary,
                    fontSize: AppSpacing.xxl,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  strings.greetingSignIn,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkMuted,
                    fontSize: AppSpacing.md,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      strings.orLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.inkMuted,
                        fontSize: AppSpacing.md,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.routeRegister),
                      child: Text(
                        strings.createNewAccount,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: colors.accentPrimary,
                          fontSize: AppSpacing.md,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.usernameOrEmail,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: colors.inkMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: AppSpacing.cardPaddingMd,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.pleaseEnterUsernameOrEmail
                      : null,
                ),
                Divider(height: 1, color: colors.border),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.password,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: colors.inkMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: AppSpacing.cardPaddingMd,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: colors.inkMuted,
                        size: AppSpacing.iconSizeXl,
                      ),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? strings.pleaseEnterYourPassword
                      : null,
                ),
                Divider(height: 1, color: colors.border),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: AppSpacing.buttonHeightPrimary,
                  child: ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: AppColors.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.radiusButton,
                      ),
                      elevation: AppSpacing.none,
                    ),
                    child: Text(
                      strings.signIn,
                      style: AppTypography.primaryButton.copyWith(
                        fontSize: AppSpacing.lg,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: GestureDetector(
                    onTap: () => context.push(AppConstants.routeForgotPassword),
                    child: Text(
                      strings.forgotPassword,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.accentPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: Text(
                    strings.orLabel,
                    style: AppTypography.caption.copyWith(
                      color: colors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SocialFullButton(
                  iconAsset: AppAssets.authFacebook,
                  label: strings.connectWithFacebook,
                  onTap: _completeSignIn,
                ),
                const SizedBox(height: AppSpacing.md),
                _SocialFullButton(
                  iconAsset: AppAssets.authGoogle,
                  label: strings.connectWithGoogle,
                  onTap: _completeSignIn,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialFullButton extends StatelessWidget {
  const _SocialFullButton({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusLg,
      child: Container(
        height: AppSpacing.buttonHeightLg,
        padding: AppSpacing.screenHorizontal,
        decoration: BoxDecoration(
          color: colors.surfaceTint,
          borderRadius: AppRadii.radiusLg,
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: AppSpacing.iconSizeXl,
              height: AppSpacing.iconSizeXl,
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.iconSizeXl),
          ],
        ),
      ),
    );
  }
}
