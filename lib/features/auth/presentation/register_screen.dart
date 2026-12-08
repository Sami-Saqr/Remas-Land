import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

/// Register screen supporting Email or Phone Number registration with automatic OTP flow.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registerWithPhone = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signUp() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final contact = _contactController.text.trim();
    final isPhone = _registerWithPhone || !contact.contains('@');
    context.push(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: contact,
        channel: isPhone ? OtpChannel.phone : OtpChannel.email,
        replaceStackOnVerify: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                const AuthBrandHeader(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  strings.createAccountHeading,
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle.copyWith(
                    color: colors.accentPrimary,
                    fontSize: AppSpacing.xl,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      strings.alreadyHaveAccountPrompt,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.inkMuted,
                        fontSize: AppSpacing.md,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.routeLogin),
                      child: Text(
                        strings.signInShort,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: colors.amberAccent,
                          fontSize: AppSpacing.md,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: colors.surfaceTint,
                    borderRadius: AppRadii.radiusMd,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ModeTab(
                          label: strings.withEmail,
                          selected: !_registerWithPhone,
                          onTap: () => setState(() {
                            _registerWithPhone = false;
                            _contactController.clear();
                          }),
                        ),
                      ),
                      Expanded(
                        child: _ModeTab(
                          label: strings.withPhone,
                          selected: _registerWithPhone,
                          onTap: () => setState(() {
                            _registerWithPhone = true;
                            _contactController.clear();
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _filledInput(
                  context: context,
                  controller: _nameController,
                  hint: strings.yourNameHint,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.pleaseEnterYourName
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                _filledInput(
                  context: context,
                  controller: _contactController,
                  hint: _registerWithPhone
                      ? strings.phoneNumberLabel
                      : strings.emailAddressLabel,
                  keyboardType: _registerWithPhone
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return _registerWithPhone
                          ? strings.pleaseEnterPhoneNumber
                          : strings.pleaseEnterEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _filledInput(
                  context: context,
                  controller: _passwordController,
                  hint: strings.password,
                  obscureText: true,
                  validator: (value) =>
                      (value == null || value.length < AppConstants.minPasswordLength)
                          ? strings.passwordMinLengthError
                          : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: AppSpacing.buttonHeightPrimary,
                  child: ElevatedButton(
                    onPressed: _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: AppColors.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.radiusButton,
                      ),
                      elevation: AppSpacing.none,
                    ),
                    child: Text(
                      strings.signUpButton,
                      style: AppTypography.primaryButton.copyWith(
                        fontSize: AppSpacing.lg,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(child: Divider(color: colors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Text(
                        strings.orUppercase,
                        style: AppTypography.caption.copyWith(
                          color: colors.inkMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: colors.border)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SocialRegisterButton(
                  iconAsset: AppAssets.authFacebook,
                  label: strings.connectWithFacebook,
                  onTap: () => context.go(AppConstants.routeHome),
                ),
                const SizedBox(height: AppSpacing.md),
                _SocialRegisterButton(
                  iconAsset: AppAssets.authGoogle,
                  label: strings.connectWithGoogle,
                  onTap: () => context.go(AppConstants.routeHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filledInput({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final colors = context.colors;
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTypography.bodyMedium.copyWith(color: colors.inkPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.bodyMedium.copyWith(color: colors.inkMuted),
        filled: true,
        fillColor: colors.inputSurface,
        border: const OutlineInputBorder(
          borderRadius: AppRadii.radiusLg,
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.chipAnimationDuration,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.compact),
        decoration: BoxDecoration(
          color: selected ? colors.brandPrimary : AppColors.transparent,
          borderRadius: AppRadii.radiusSm,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.bodySemiBold.copyWith(
            color: selected ? AppColors.onPrimary : colors.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _SocialRegisterButton extends StatelessWidget {
  const _SocialRegisterButton({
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
