import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/add_card_screen.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';

/// Available saved cards screen matching Figma node 268:4027.
class AvailableCardsScreen extends StatefulWidget {
  const AvailableCardsScreen({
    required this.totalPiasters,
    this.discountPiasters = 0,
    super.key,
  });

  final int totalPiasters;
  final int discountPiasters;

  @override
  State<AvailableCardsScreen> createState() => _AvailableCardsScreenState();
}

class _AvailableCardsScreenState extends State<AvailableCardsScreen> {
  final List<_SavedCardItem> _cards = [
    const _SavedCardItem(
      id: 'card_1',
      last4: '4512',
      expiry: '07/30',
      isDefault: true,
    ),
    const _SavedCardItem(
      id: 'card_2',
      last4: '5142',
      expiry: '07/30',
      isDefault: false,
    ),
  ];

  String _selectedId = 'card_1'; // or 'cod'

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                children: [
                  Text(
                    context.strings.paymentMethodTitle,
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
                        ? 'البطاقات المحفوظة على هذا الحساب'
                        : 'Cards saved on this account',
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      color: isDark ? colors.inkMuted : AppColors.authGreen300,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final card in _cards) ...[
                    _SelectableCardTile(
                      selected: _selectedId == card.id,
                      onTap: () => setState(() => _selectedId = card.id),
                      leading: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.inkPureBlack,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'VISA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: isAr
                          ? 'بطاقة **** ${card.last4}'
                          : 'Card **** **** **** ${card.last4}',
                      subtitle: isAr
                          ? 'تنتهي في ${card.expiry}'
                          : 'Expires ${card.expiry}',
                      showDefaultBadge: card.isDefault,
                    ),
                    const SizedBox(height: 10),
                  ],
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AddCardScreen(
                            totalPiasters: widget.totalPiasters,
                            discountPiasters: widget.discountPiasters,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark
                            ? colors.authInputBg
                            : AppColors.authGreen200Bg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? colors.authInputBorder
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.authGreen500,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAr ? 'إضافة بطاقة جديدة' : 'Add New Card',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isAr ? 'متاح أيضاً' : 'Also Available',
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 13,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SelectableCardTile(
                    selected: _selectedId == 'cod',
                    onTap: () => setState(() => _selectedId = 'cod'),
                    leading: Icon(
                      Icons.payments_outlined,
                      size: 20,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                    ),
                    title: context.strings.paymentCashOnDelivery,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                8,
                24,
                MediaQuery.paddingOf(context).bottom + 16,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final isCod = _selectedId == 'cod';
                    final selectedCard = _cards.firstWhere(
                      (c) => c.id == _selectedId,
                      orElse: () => _cards.first,
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CheckoutScreen(
                          useVisa: !isCod,
                          cardLast4: selectedCard.last4,
                          cardExpiry: selectedCard.expiry,
                          discountPiasters: widget.discountPiasters,
                        ),
                      ),
                    );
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
                        ? (_selectedId == 'cod'
                              ? 'المتابعة بالدفع عند الاستلام'
                              : 'استخدام هذه البطاقة')
                        : 'Use This Card',
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 15,
                      color: AppColors.figmaBg,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedCardItem {
  const _SavedCardItem({
    required this.id,
    required this.last4,
    required this.expiry,
    required this.isDefault,
  });

  final String id;
  final String last4;
  final String expiry;
  final bool isDefault;
}

class _SelectableCardTile extends StatelessWidget {
  const _SelectableCardTile({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    this.subtitle,
    this.showDefaultBadge = false,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final bool showDefaultBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.inkPureBlack,
                          ),
                        ),
                      ),
                      if (showDefaultBadge) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.authGreen500,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            context.strings.defaultBadgeLabel,
                            style: AppTypography.micro.copyWith(
                              fontSize: 9,
                              color: AppColors.figmaBg,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: AppTypography.micro.copyWith(
                        fontSize: 10,
                        color: isDark
                            ? colors.inkMuted
                            : AppColors.authGreen300,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.authGreen200
                      : AppColors.authGreen500,
                  width: 1.5,
                ),
                color: selected ? AppColors.authGreen200Bg : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.authGreen500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
