import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/payment_otp_screen.dart';

/// Add New Visa Information screen matching Figma nodes 214:2842 (valid) and
/// 251:4450 (validation error state).
class AddCardScreen extends StatefulWidget {
  const AddCardScreen({
    required this.totalPiasters,
    this.discountPiasters = 0,
    super.key,
  });

  final int totalPiasters;
  final int discountPiasters;

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _numberController = TextEditingController(text: '4532123456785435');
  final _holderController = TextEditingController(text: 'UI ELEMENT');
  final _expiryController = TextEditingController(text: '07/30');
  final _cvcController = TextEditingController(text: '412');

  bool _saveCard = true;
  bool _submitted = false;

  @override
  void dispose() {
    _numberController.dispose();
    _holderController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  String get _digitsOnly =>
      _numberController.text.replaceAll(RegExp(r'\D'), '');

  bool get _isNumberValid => _digitsOnly.length == 16;
  bool get _isCvcValid =>
      _cvcController.text.replaceAll(RegExp(r'\D'), '').length == 3;
  bool get _isFormValid =>
      _isNumberValid &&
      _isCvcValid &&
      _holderController.text.trim().isNotEmpty &&
      _expiryController.text.trim().isNotEmpty;

  String get _maskedCard {
    final d = _digitsOnly;
    final last4 = d.length >= 4 ? d.substring(d.length - 4) : d.padLeft(4, '*');
    return '**** **** **** $last4';
  }

  void _onConfirm() {
    setState(() => _submitted = true);
    if (!_isFormValid) return;

    final d = _digitsOnly;
    final last4 = d.substring(d.length - 4);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentOtpScreen(
          cardLast4: last4,
          cardExpiry: _expiryController.text.trim(),
          totalPiasters: widget.totalPiasters,
          discountPiasters: widget.discountPiasters,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final showNumberError = _submitted && !_isNumberValid;
    final showCvcError = _submitted && !_isCvcValid;

    final isAr = context.isArabic;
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live Visa card preview
                    Container(
                      height: 192,
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.visaCardGradientStart,
                            AppColors.visaCardGradientMid,
                            AppColors.visaCardGradientEnd,
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Bank Name',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Visa',
                                style: AppTypography.bodySemiBold.copyWith(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            _maskedCard,
                            style: AppTypography.bodySemiBold.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 17,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const SizedBox(width: 110),
                              Text(
                                'Valid\nTHRU',
                                style: AppTypography.micro.copyWith(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontSize: 8,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _expiryController.text.isEmpty
                                    ? '07/30'
                                    : _expiryController.text,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            _holderController.text.isEmpty
                                ? 'UI ELEMENT'
                                : _holderController.text.toUpperCase(),
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 14,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _CardInputField(
                      label: isAr ? 'رقم البطاقة' : 'Card Number',
                      controller: _numberController,
                      hint: '**** **** **** 5435',
                      keyboardType: TextInputType.number,
                      hasError: showNumberError,
                      errorText: isAr
                          ? 'رقم البطاقة يجب أن يكون ١٦ رقماً'
                          : 'card number must be 16 digit',
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _CardInputField(
                      label: isAr ? 'اسم حامل البطاقة' : 'Card Holder Name',
                      controller: _holderController,
                      hint: isAr ? 'الاسم كما يظهر على البطاقة' : 'CARD HOLDER',
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _CardInputField(
                            label: isAr ? 'تاريخ الانتهاء' : 'Expire Date',
                            controller: _expiryController,
                            hint: '07/30',
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CardInputField(
                            label: 'CVC',
                            controller: _cvcController,
                            hint: '***',
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            hasError: showCvcError,
                            errorText: isAr ? '٣ أرقام' : '3 digit',
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => setState(() => _saveCard = !_saveCard),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: Checkbox(
                              value: _saveCard,
                              activeColor: AppColors.authGreen500,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (v) =>
                                  setState(() => _saveCard = v ?? true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isAr
                                  ? 'حفظ بيانات بطاقتك، جميع المعلومات سرية وآمنة.'
                                  : "Save Your Card Information , It's Confidential.",
                              style: AppTypography.micro.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? colors.inkPrimary
                                    : AppColors.inkPureBlack,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _onConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (_submitted && !_isFormValid)
                              ? AppColors.authGreen100
                              : AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.strings.confirm,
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

class _CardInputField extends StatelessWidget {
  const _CardInputField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.hasError = false,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool hasError;
  final String? errorText;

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
            fontWeight: FontWeight.w600,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: hasError
                ? AppColors.dangerInputBg
                : (isDark ? colors.surface : AppColors.figmaCardBg),
            borderRadius: BorderRadius.circular(12),
            border: hasError
                ? Border.all(color: AppColors.authForgotRed)
                : null,
          ),
          alignment: AlignmentDirectional.centerStart,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            onChanged: onChanged,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.5,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: AppTypography.caption.copyWith(
                fontSize: 12,
                color: AppColors.authGreen300,
              ),
            ),
          ),
        ),
        if (hasError && errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: AppTypography.micro.copyWith(
              fontSize: 10,
              color: AppColors.authForgotRed,
            ),
          ),
        ],
      ],
    );
  }
}
