import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';

export 'auth_social_and_tabs_widget.dart';

/// Rounded filled input matching the Figma Auth design system.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.hint,
    required this.iconAsset,
    this.obscureText = false,
    this.onToggleObscure,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final String iconAsset;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    OutlineInputBorder buildBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: AppRadii.radiusAuthInput,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      style: AppTypography.authInput.copyWith(
        fontSize: 13,
        color: colors.inkPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.authInput.copyWith(
          color: colors.authInputText,
        ),
        filled: true,
        fillColor: colors.authInputBg,
        isDense: true,
        constraints: const BoxConstraints(minHeight: AppSpacing.authInputHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 19,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.compact,
            end: AppSpacing.xs,
          ),
          child: SvgPicture.asset(
            iconAsset,
            width: AppSpacing.authIconSize,
            height: AppSpacing.authIconSize,
            colorFilter: ColorFilter.mode(
              colors.authInputText,
              BlendMode.srcIn,
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: AppSpacing.authIconSize + AppSpacing.md,
          minHeight: AppSpacing.authIconSize,
        ),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: colors.authInputText,
                  size: AppSpacing.iconSizeLg,
                ),
              ),
        border: buildBorder(colors.authInputBorder, 0.5),
        enabledBorder: buildBorder(colors.authInputBorder, 0.5),
        focusedBorder: buildBorder(colors.authInputFocusedBorder, 1),
        errorBorder: buildBorder(colors.error, 1),
        focusedErrorBorder: buildBorder(colors.error, 1),
      ),
    );
  }
}

/// Full-width pill CTA button used across Onboarding and Auth screens.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: AppSpacing.authButtonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.authPrimary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: colors.authSocialBorder,
          elevation: AppSpacing.none,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.radiusAuthButton,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.authButton,
        ),
      ),
    );
  }
}

/// Bottom prompt text with inline bold navigation action.
class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
    super.key,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            prompt,
            style: AppTypography.caption.copyWith(
              height: 14 / 12,
              color: colors.authMutedLink,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionLabel,
              style: AppTypography.caption.copyWith(
                height: 14 / 12,
                fontWeight: FontWeight.w700,
                color: colors.authLink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle back button for minimal full-screen Auth sub-pages.
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: AppSpacing.iconSizeLg,
          color: colors.authHeading,
        ),
      ),
    );
  }
}
