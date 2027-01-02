/// Register screen matching Figma nodes 450:4135 (EN) and 505:63027 (AR).
///
/// Includes Customer / Market selector (tapping Market opens
/// [MarketBusinessTypeScreen] and returns the selected business type),
/// 4 registration fields, Next CTA, and Facebook / Google / Apple sign-in.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/domain/market_business_type.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_account_type_selector_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';

/// Register screen with Customer/Market selection, form fields, and social CTAs.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onAccountTypeSelected(UserAccountType type) async {
    final authCubit = context.read<AuthCubit>();
    if (type == UserAccountType.customer) {
      await authCubit.setAccountType(UserAccountType.customer);
      return;
    }

    final chosen = await context.push<MarketBusinessType>(
      AppConstants.routeMarketBusinessType,
      extra: authCubit.state.marketBusinessType,
    );
    if (!mounted || chosen == null) return;
    await authCubit.setMarketBusinessType(chosen);
  }

  void _signUp() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.push(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: _emailController.text.trim(),
        channel: OtpChannel.email,
        replaceStackOnVerify: true,
      ),
    );
  }

  Future<void> _socialSignIn() async {
    await context.read<AuthCubit>().signIn();
    if (mounted) {
      context.go(AppConstants.routeHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final authState = context.watch<AuthCubit>().state;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xxl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthBrandHeader(
                  title: isArabic ? null : strings.freshnessStartWithYou,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthAccountTypeSelector(
                  selectedType: authState.accountType,
                  onChanged: _onAccountTypeSelected,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthTextField(
                  controller: _usernameController,
                  hint: strings.userNameHint,
                  iconAsset: AppAssets.authUser,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.pleaseEnterYourName
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _emailController,
                  hint: strings.emailAddressLabel,
                  iconAsset: AppAssets.authMail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.pleaseEnterEmail
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _passwordController,
                  hint: strings.yourPasswordHint,
                  iconAsset: AppAssets.authLock,
                  obscureText: _obscurePassword,
                  onToggleObscure: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      (value == null ||
                          value.length < AppConstants.minPasswordLength)
                      ? strings.passwordMinLengthError
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _confirmPasswordController,
                  hint: strings.confirmYourPasswordHint,
                  iconAsset: AppAssets.authLock,
                  obscureText: _obscureConfirm,
                  onToggleObscure: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return strings.passwordsDoNotMatch;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthPrimaryButton(
                  label: strings.nextButton,
                  onPressed: _signUp,
                ),
                const SizedBox(height: AppSpacing.md),
                const AuthOrDivider(),
                const SizedBox(height: AppSpacing.xs),
                AuthSocialSection(
                  onFacebookTap: _socialSignIn,
                  onGoogleTap: _socialSignIn,
                  onAppleTap: _socialSignIn,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFooterPrompt(
                  prompt: strings.alreadyHaveAccountPrompt,
                  actionLabel: strings.signInShort,
                  onTap: () => context.go(AppConstants.routeLogin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
