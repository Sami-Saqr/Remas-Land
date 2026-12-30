import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// About Us screen matching Figma node 268:4779.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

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
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'عن ريماس لاند' : 'About Remas Land',
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAr
                          ? 'ريماس لاند بيت ألبان مصري أصيل. بدأنا عام ٢٠١٩ بقطيع واحد ووحدة بسترة صغيرة ووعد واضح: حليب طازج يصل إلى مطبخك في نفس يوم مغادرته المزرعة.\nاليوم ننتج الحليب الطازج والزبادي والجبن الأبيض والفيتا في مصر، ونوصلها مبردة في نفس اليوم إلى القاهرة والجيزة والدلتا.'
                          : 'Remas Land is an Egyptian dairy house. We started in 2019 with one herd, one small pasteuriser and a promise: milk that reaches your kitchen the same day it leaves the farm.\nToday we make fresh milk, yogurt, white cheese and feta in Egypt and deliver across Cairo, Giza and the Delta, cold and on the same day.',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        height: 1.6,
                        color: isDark
                            ? colors.inkSecondary
                            : AppColors.authGreen500,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // 3-column stats card
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? colors.border
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatColumn(
                                value: '2008',
                                label: isAr ? 'سنة التأسيس' : 'Founded',
                              ),
                            ),
                            VerticalDivider(
                              width: 1,
                              color: AppColors.authGreen200.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '12,000+',
                                label: isAr ? 'عائلة' : 'Families',
                              ),
                            ),
                            VerticalDivider(
                              width: 1,
                              color: AppColors.authGreen200.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '230',
                                label: isAr ? 'منتج' : 'Products',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isAr ? 'قيمنا ومبادئنا' : 'What We Stand For',
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? colors.border
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: Column(
                        children: [
                          _ValueRow(
                            icon: Icons.eco_outlined,
                            title: isAr ? 'طازج يومياً' : 'Fresh every day',
                            trailingText: isAr
                                ? 'تعبئة ٥ صباحاً'
                                : 'Bottled at 5 AM',
                          ),
                          Divider(
                            height: 1,
                            color: AppColors.authGreen200.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          _ValueRow(
                            icon: Icons.home_outlined,
                            title: isAr
                                ? 'مزرعتنا وقطيعنا'
                                : 'Own farm, Own herd',
                            trailingText: isAr ? 'مصر' : 'Egypt',
                          ),
                          Divider(
                            height: 1,
                            color: AppColors.authGreen200.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          _ValueRow(
                            icon: Icons.ac_unit_rounded,
                            title: isAr
                                ? 'سلسلة تبريد حتى الباب'
                                : 'Cold chain to the door',
                            trailingText: '2 - 6 °C',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        isAr
                            ? 'مصر  •  Info@remasland.com'
                            : 'Egypt  •  Info@remasland.com',
                        style: AppTypography.micro.copyWith(
                          fontSize: 10.5,
                          color: AppColors.authGreen200,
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

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: AppTypography.sectionTitle.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.micro.copyWith(
            fontSize: 10.5,
            color: AppColors.authGreen200,
          ),
        ),
      ],
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.icon,
    required this.title,
    required this.trailingText,
  });

  final IconData icon;
  final String title;
  final String trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.authGreen500,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: AppColors.figmaBg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 13.5,
                color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
              ),
            ),
          ),
          Text(
            trailingText,
            style: AppTypography.micro.copyWith(
              fontSize: 10.5,
              color: AppColors.authGreen200,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.authGreen200,
          ),
        ],
      ),
    );
  }
}
