import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Single 48x48 rounded OTP digit input cell matching Figma confirmation design.
class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasDigit = controller.text.isNotEmpty;
    final isFocused = focusNode.hasFocus;
    final borderColor = (hasDigit || isFocused)
        ? colors.authInputFocusedBorder
        : colors.authInputBorder;

    return SizedBox(
      width: AppSpacing.otpBoxWidth,
      height: AppSpacing.otpBoxHeight,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTypography.caption.copyWith(
          fontSize: 14,
          color: colors.inkPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: colors.surface,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadii.radiusLg,
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadii.radiusLg,
            borderSide: BorderSide(color: colors.authPrimary, width: 1.5),
          ),
        ),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
