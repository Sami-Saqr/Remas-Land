import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// Change Password screen matching Figma node 281:5725.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentController = TextEditingController(text: '•••••••••••');
  final _newController = TextEditingController(text: 'Remas#2026');
  final _confirmController = TextEditingController(text: 'Remas#2026');

  bool _obscureCurrent = true;
  bool _obscureNew = false;
  bool _obscureConfirm = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newController.text.length >= 8;
  bool get _hasNumber => RegExp(r'\d').hasMatch(_newController.text);
  bool get _hasCapital => RegExp(r'[A-Z]').hasMatch(_newController.text);
  bool get _hasSymbol =>
      RegExp(r'[!@#$%^&*(),.?":{}|<>_\-]').hasMatch(_newController.text);

  int get _metCount => [
    _hasMinLength,
    _hasNumber,
    _hasCapital,
    _hasSymbol,
  ].where((ok) => ok).length;

  void _updatePassword() {
    FocusScope.of(context).unfocus();
    final isAr = context.isArabic;
    if (_metCount < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAr
                ? 'يرجى استيفاء جميع متطلبات كلمة المرور'
                : 'Please satisfy all password requirements',
          ),
        ),
      );
      return;
    }
    if (_newController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.passwordsDoNotMatch)),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr ? 'تم تحديث كلمة المرور بنجاح' : 'Password updated successfully',
        ),
        duration: AppConstants.snackbarShortDuration,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    final strengthLabel = switch (_metCount) {
      4 => isAr ? 'قوية' : 'Strong',
      3 => isAr ? 'جيدة' : 'Good',
      2 => isAr ? 'متوسطة' : 'Fair',
      _ => isAr ? 'ضعيفة' : 'Weak',
    };
    final strengthColor = switch (_metCount) {
      4 => AppColors.passwordStrongGreen,
      3 => AppColors.passwordGoodLime,
      2 => AppColors.accentAmber,
      _ => AppColors.authForgotRed,
    };
    final activeBars = switch (_metCount) {
      4 => 3,
      3 => 2,
      >= 1 => 1,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBrandHeader(showBackButton: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'تغيير كلمة المرور' : 'Change Password',
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAr
                          ? 'استخدم ٨ أحرف على الأقل مع رقم واحد'
                          : 'Use at least 8 characters with one number',
                      style: AppTypography.micro.copyWith(
                        fontSize: 10.5,
                        color: isDark
                            ? colors.inkMuted
                            : AppColors.authGreen300,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PasswordField(
                      label: isAr ? 'كلمة المرور الحالية' : 'Current password',
                      controller: _currentController,
                      obscure: _obscureCurrent,
                      onToggle: () =>
                          setState(() => _obscureCurrent = !_obscureCurrent),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    _PasswordField(
                      label: isAr ? 'كلمة المرور الجديدة' : 'New password',
                      controller: _newController,
                      obscure: _obscureNew,
                      onToggle: () =>
                          setState(() => _obscureNew = !_obscureNew),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    _PasswordField(
                      label: isAr
                          ? 'تأكيد كلمة المرور الجديدة'
                          : 'Confirm new password',
                      controller: _confirmController,
                      obscure: _obscureConfirm,
                      onToggle: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    // Password strength bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isAr ? 'قوة كلمة المرور' : 'Password strength',
                          style: AppTypography.micro.copyWith(
                            fontSize: 10.5,
                            color: isDark
                                ? colors.inkSecondary
                                : AppColors.authGreen300,
                          ),
                        ),
                        Text(
                          strengthLabel,
                          style: AppTypography.micro.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: strengthColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(3, (i) {
                        return Expanded(
                          child: Container(
                            height: 5,
                            margin: EdgeInsetsDirectional.only(
                              end: i < 2 ? 6 : 0,
                            ),
                            decoration: BoxDecoration(
                              color: i < activeBars
                                  ? strengthColor
                                  : AppColors.authGreen100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      isAr ? 'يجب أن تحتوي على' : 'Must Include',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 13,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? colors.border
                              : AppColors.authGreen200.withValues(alpha: 0.7),
                          width: 0.7,
                        ),
                      ),
                      child: Column(
                        children: [
                          _RequirementRow(
                            label: isAr
                                ? '٨ أحرف على الأقل'
                                : 'At least 8 characters',
                            met: _hasMinLength,
                          ),
                          const _SoftDivider(),
                          _RequirementRow(
                            label: isAr ? 'رقم واحد على الأقل' : 'One number',
                            met: _hasNumber,
                          ),
                          const _SoftDivider(),
                          _RequirementRow(
                            label: isAr
                                ? 'حرف كبير واحد'
                                : 'One capital letter',
                            met: _hasCapital,
                          ),
                          const _SoftDivider(),
                          _RequirementRow(
                            label: isAr ? 'رمز خاص واحد' : 'One symbol',
                            met: _hasSymbol,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _updatePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.strings.updatePasswordButton,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : AppColors.figmaCardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  onChanged: onChanged,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.5,
                    color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onToggle,
                child: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: AppColors.authGreen200,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(
            Icons.check_rounded,
            size: 18,
            color: met
                ? (isDark ? AppColors.navTeal : AppColors.authGreen500)
                : AppColors.authGreen100,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftDivider extends StatelessWidget {
  const _SoftDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: AppColors.authGreen200.withValues(alpha: 0.35),
    );
  }
}
