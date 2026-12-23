import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/available_cards_screen.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';

/// Selected delivery date & time slot picker matching Figma node 268:3510.
class DeliveryDateScreen extends StatefulWidget {
  const DeliveryDateScreen({
    required this.useVisa,
    required this.totalPiasters,
    this.discountPiasters = 0,
    super.key,
  });

  final bool useVisa;
  final int totalPiasters;
  final int discountPiasters;

  @override
  State<DeliveryDateScreen> createState() => _DeliveryDateScreenState();
}

class _DeliveryDateScreenState extends State<DeliveryDateScreen> {
  static const List<({String day, String num})> _days = [
    (day: 'Sun', num: '20'),
    (day: 'Mon', num: '21'),
    (day: 'Tue', num: '22'),
    (day: 'Wed', num: '23'),
    (day: 'Thu', num: '24'),
  ];

  static const List<String> _morningSlots = [
    '7:00 - 9:00 AM',
    '9:00 - 11:00 AM',
    '11:00 - 1:00 PM',
    '1:00 - 3:00 PM',
  ];

  static const List<String> _afternoonSlots = [
    '3:00 - 5:00 PM',
    '5:00 - 7:00 PM',
    '7:00 - 11:00 PM',
    '9:00 - 11:00 PM',
  ];

  int _selectedDayIndex = 2;
  String _selectedSlot = _morningSlots.first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    String dayLabel(String d) {
      if (!isAr) return d;
      return switch (d) {
        'Sun' => 'الأحد',
        'Mon' => 'الاثنين',
        'Tue' => 'الثلاثاء',
        'Wed' => 'الأربعاء',
        'Thu' => 'الخميس',
        _ => d,
      };
    }
    final day = _days[_selectedDayIndex];
    final totalEgp =
        (widget.totalPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2);
    final currency = context.strings.currencyCode;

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
                    Text(
                      isAr ? 'متى تفضل التوصيل؟' : 'When should we deliver?',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 15,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAr
                          ? 'رقم الطلب: 213215412354'
                          : 'Order ID:213215412354',
                      style: AppTypography.micro.copyWith(
                        fontSize: 10,
                        color: isDark ? colors.inkMuted : AppColors.authGreen300,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_days.length, (index) {
                        final item = _days[index];
                        final selected = index == _selectedDayIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDayIndex = index),
                          child: Container(
                            width: 58,
                            height: 60,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.authGreen500
                                  : (isDark
                                      ? colors.surface
                                      : AppColors.figmaCardBg),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayLabel(item.day),
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10,
                                    color: selected
                                        ? AppColors.figmaBg
                                        : (isDark
                                            ? colors.inkSecondary
                                            : AppColors.authGreen300),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.num,
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 14,
                                    color: selected
                                        ? AppColors.figmaBg
                                        : (isDark
                                            ? colors.inkPrimary
                                            : AppColors.authGreen500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isAr ? 'صباحاً' : 'Morning',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 14,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SlotGrid(
                      slots: _morningSlots,
                      selectedSlot: _selectedSlot,
                      onSelect: (s) => setState(() => _selectedSlot = s),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isAr ? 'مساءً' : 'Afternoon',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 14,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SlotGrid(
                      slots: _afternoonSlots,
                      selectedSlot: _selectedSlot,
                      onSelect: (s) => setState(() => _selectedSlot = s),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          if (widget.useVisa) {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AvailableCardsScreen(
                                  totalPiasters: widget.totalPiasters,
                                  discountPiasters: widget.discountPiasters,
                                ),
                              ),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CheckoutScreen(
                                  discountPiasters: widget.discountPiasters,
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr
                              ? 'تأكيد ${dayLabel(day.day)} ${day.num} ديسمبر • $totalEgp $currency'
                              : 'confirm ${day.day} ${day.num} Dec , $_selectedSlot . $totalEgp EGP',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 12.5,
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

class _SlotGrid extends StatelessWidget {
  const _SlotGrid({
    required this.slots,
    required this.selectedSlot,
    required this.onSelect,
  });

  final List<String> slots;
  final String selectedSlot;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 10,
        childAspectRatio: 2.15,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        final selected = slot == selectedSlot;
        return GestureDetector(
          onTap: () => onSelect(slot),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.authGreen500
                  : (isDark ? colors.surface : AppColors.figmaCardBg),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  slot,
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 12,
                    color: selected
                        ? AppColors.figmaBg
                        : (isDark ? colors.inkPrimary : AppColors.authGreen500),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  selected
                      ? (context.isArabic ? 'محدد' : 'Selected')
                      : (context.isArabic ? 'متاح' : 'Available'),
                  style: AppTypography.micro.copyWith(
                    fontSize: 10,
                    color: selected
                        ? AppColors.authGreen50.withValues(alpha: 0.85)
                        : (isDark ? colors.inkMuted : AppColors.authGreen300),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
