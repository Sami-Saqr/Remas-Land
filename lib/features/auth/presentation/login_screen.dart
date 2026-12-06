import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

import '../../../core/constants/app_strings.dart';

/// Login screen matching screenshots/4 - Login.png.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    await ref.read(prefsServiceProvider).setLoggedIn(true);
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
            horizontal: AppSpacing.double24,
            vertical: AppSpacing.double16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.double8),
                const AuthBrandHeader(mascotSize: 140, logoHeight: 88),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.welcomeBack,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle.copyWith(
                    color: AppColors.primary,
                    fontSize: AppSpacing.double24,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.greetingSignIn,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.inkMuted,
                    fontSize: AppSpacing.double12,
                  ),
                ),
                const SizedBox(height: AppSpacing.double2),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      AppStrings.Or,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.inkMuted,
                        fontSize: AppSpacing.double12,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.routeRegister),
                      child: Text(
                        AppStrings.createNewAccount,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: AppColors.primary,
                          fontSize: AppSpacing.double12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.double20),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: AppStrings.usernameOrEmail,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.inkMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.double12,
                      vertical: AppSpacing.double12,
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.pleaseEnterUsernameOrEmail
                      : null,
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: AppSpacing.double8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: AppStrings.password,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.inkMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.double12,
                      vertical: AppSpacing.double12,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.inkMuted,
                        size: AppSpacing.double22,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppStrings.pleaseEnterYourPassword
                      : null,
                ),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: AppSpacing.double20),
                SizedBox(
                  height: AppSpacing.double52,
                  child: ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navNavy,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.double14,
                        ),
                      ),
                      elevation: AppSpacing.zero,
                    ),
                    child: Text(
                      AppStrings.signIn,
                      style: AppTypography.bodySemiBold.copyWith(
                        color: AppColors.onPrimary,
                        fontSize: AppSpacing.double16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.double12),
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
                const SizedBox(height: AppSpacing.double16),
                Center(
                  child: Text(
                    AppStrings.Or,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                /// todo this section need to refactor as a design
                const SizedBox(height: AppSpacing.lg),
                _SocialFullButton(
                  iconAsset: AppAssets.authFacebook,
                  label: 'Connect with Facebook',
                  onTap: _completeSignIn,
                ),
                const SizedBox(height: AppSpacing.md),
                _SocialFullButton(
                  iconAsset: AppAssets.authGoogle,
                  label: 'Connect with Google',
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
      borderRadius: BorderRadius.circular(AppSpacing.double12),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.double16),
        decoration: BoxDecoration(
          color: AppColors.surfaceTint,
          borderRadius: BorderRadius.circular(AppSpacing.double12),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: AppSpacing.double22,
              height: AppSpacing.double22,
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
            const SizedBox(width: AppSpacing.double22),
          ],
        ),
      ),
    );
  }
}
