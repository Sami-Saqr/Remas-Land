import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_account_type_selector_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_form_widgets.dart';

/// Login screen matching Figma Mail & Phone tabbed authentication layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPhoneMode = false;
  bool _obscurePassword = true;
  late UserAccountType _selectedAccountType;

  @override
  void initState() {
    super.initState();
    _selectedAccountType = context.read<AuthCubit>().state.accountType;
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _completeSignIn() async {
    await context.read<AuthCubit>().signIn(accountType: _selectedAccountType);
    if (mounted) {
      context.go(AppConstants.routeHome);
    }
  }

  Future<void> _signIn() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _completeSignIn();
    }
  }

  void _switchMode(bool phoneMode) {
    if (_isPhoneMode == phoneMode) return;
    setState(() {
      _isPhoneMode = phoneMode;
      _identifierController.clear();
    });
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
            vertical: AppSpacing.xxl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthBrandHeader(
                  title: strings.freshnessStartWithYou,
                  subtitle: strings.freshnessJustATapAway,
                  subtitleFontSize: 12,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthAccountTypeSelector(
                  selectedType: _selectedAccountType,
                  onChanged: (type) {
                    setState(() => _selectedAccountType = type);
                    context.read<AuthCubit>().setAccountType(type);
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthChannelTabs(
                  isPhoneSelected: _isPhoneMode,
                  onChanged: _switchMode,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthTextField(
                  controller: _identifierController,
                  hint: _isPhoneMode
                      ? strings.phoneNumberLabel
                      : strings.emailAddressOrUsernameHint,
                  iconAsset: _isPhoneMode
                      ? AppAssets.authPhone
                      : AppAssets.authMail,
                  keyboardType: _isPhoneMode
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return _isPhoneMode
                          ? strings.pleaseEnterPhoneNumber
                          : strings.pleaseEnterUsernameOrEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _passwordController,
                  hint: strings.yourPasswordHint,
                  iconAsset: AppAssets.authLock,
                  obscureText: _obscurePassword,
                  onToggleObscure: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  textInputAction: TextInputAction.done,
                  validator: (value) => (value == null || value.isEmpty)
                      ? strings.pleaseEnterYourPassword
                      : null,
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: GestureDetector(
                    onTap: () => context.push(
                      AppConstants.routeForgotPassword,
                      extra: _isPhoneMode ? OtpChannel.phone : OtpChannel.email,
                    ),
                    child: Text(
                      strings.forgetPasswordLink,
                      style: AppTypography.authMicro.copyWith(
                        color: colors.authDangerLink,
                        decoration: TextDecoration.underline,
                        decorationColor: colors.authDangerLink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AuthPrimaryButton(
                  label: strings.loginButton,
                  onPressed: _signIn,
                ),
                const SizedBox(height: AppSpacing.xxl),
                const AuthOrDivider(),
                const SizedBox(height: AppSpacing.xs),
                AuthSocialSection(
                  onFacebookTap: _completeSignIn,
                  onGoogleTap: _completeSignIn,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFooterPrompt(
                  prompt: strings.dontHaveAccountPrompt,
                  actionLabel: strings.signUpShort,
                  onTap: () => context.go(AppConstants.routeRegister),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
