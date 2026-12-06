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
    return Scaffold(
      backgroundColor: AppColors.surface,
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
                  AppStrings.welcomeBack,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle.copyWith(
                    color: AppColors.primary,
                    fontSize: AppSpacing.xxl,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.greetingSignIn,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.inkMuted,
                    fontSize: AppSpacing.md,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      AppStrings.orLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.inkMuted,
                        fontSize: AppSpacing.md,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.routeRegister),
                      child: Text(
                        AppStrings.createNewAccount,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: AppColors.primary,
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
                  decoration: InputDecoration(
                    hintText: AppStrings.usernameOrEmail,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.inkMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: AppSpacing.cardPaddingMd,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? AppStrings.pleaseEnterUsernameOrEmail
                      : null,
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: AppStrings.password,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.inkMuted,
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
                        color: AppColors.inkMuted,
                        size: AppSpacing.iconSizeXl,
                      ),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? AppStrings.pleaseEnterYourPassword
                      : null,
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: AppSpacing.buttonHeightPrimary,
                  child: ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navNavy,
                      foregroundColor: AppColors.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.radiusButton,
                      ),
                      elevation: AppSpacing.none,
                    ),
                    child: Text(
                      AppStrings.signIn,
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
                      AppStrings.forgotPassword,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: Text(
                    AppStrings.orLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SocialFullButton(
                  iconAsset: AppAssets.authFacebook,
                  label: AppStrings.connectWithFacebook,
                  onTap: _completeSignIn,
                ),
                const SizedBox(height: AppSpacing.md),
                _SocialFullButton(
                  iconAsset: AppAssets.authGoogle,
                  label: AppStrings.connectWithGoogle,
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
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusLg,
      child: Container(
        height: AppSpacing.buttonHeightLg,
        padding: AppSpacing.screenHorizontal,
        decoration: const BoxDecoration(
          color: AppColors.surfaceTint,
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
                  color: AppColors.navNavy,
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
