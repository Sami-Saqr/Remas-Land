import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';
import 'package:remas_land/features/cart/presentation/payment_failed_screen.dart';

/// 6-digit bank payment confirmation screen matching Figma node 251:4558.
class PaymentOtpScreen extends StatefulWidget {
  const PaymentOtpScreen({
    required this.cardLast4,
    required this.cardExpiry,
    required this.totalPiasters,
    this.discountPiasters = 0,
    super.key,
  });

  final String cardLast4;
  final String cardExpiry;
  final int totalPiasters;
  final int discountPiasters;

  @override
  State<PaymentOtpScreen> createState() => _PaymentOtpScreenState();
}

class _PaymentOtpScreenState extends State<PaymentOtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _confirmPayment() {
    final code = _controllers.map((c) => c.text.trim()).join();
    if (code == '000000') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PaymentFailedScreen(
            cardLast4: widget.cardLast4,
            totalPiasters: widget.totalPiasters,
            discountPiasters: widget.discountPiasters,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          useVisa: true,
          cardLast4: widget.cardLast4,
          cardExpiry: widget.cardExpiry,
          discountPiasters: widget.discountPiasters,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            isAr ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
            size: 28,
            color: isDark ? colors.inkPrimary : AppColors.authGreen500,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark
                      ? colors.surfaceTint
                      : AppColors.authGreen100.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 26,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAr ? 'أدخل الرمز المكون من ٦ أرقام' : 'Enter The 6-Digit Code',
                style: AppTypography.sectionTitle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isAr
                    ? 'أرسله البنك إلى الرقم المنتهي بـ 2244 لتأكيد الدفع'
                    : 'your bank sent it to the phone ending 2244 to confirm payment',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
              ),
              const SizedBox(height: 28),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 48,
                      height: 52,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _nodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 5) {
                            _nodes[index + 1].requestFocus();
                          } else if (value.isEmpty && index > 0) {
                            _nodes[index - 1].requestFocus();
                          }
                        },
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 16,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor:
                              isDark ? colors.surface : Colors.transparent,
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _controllers[index].text.isNotEmpty
                                  ? AppColors.authGreen500
                                  : AppColors.authGreen200,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.authGreen500,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.authGreen500,
                    foregroundColor: AppColors.figmaBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isAr ? 'تأكيد الدفع' : 'Confirm Payment',
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 15,
                      color: AppColors.figmaBg,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? colors.surface : AppColors.onPrimary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.authGreen200.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 22,
                      color: AppColors.authGreen200,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isAr
                            ? 'لا تشارك هذا الرمز مع أي شخص، بما في ذلك المندوب أو أي متصل يدّعي أنه من فريقنا.'
                            : 'Never share this code with anyone , including a driver or a caller claiming to be from us',
                        style: AppTypography.micro.copyWith(
                          fontSize: 10.5,
                          color: AppColors.authGreen200,
                          height: 1.35,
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
