import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// Help & FAQs screen with expandable answers about delivery, cold chain, and orders.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final faqs = strings.faqs;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.helpAndFaqsTitle),
      ),
      body: ListView(
        padding: AppSpacing.cardPaddingLg,
        children: [
          Text(
            strings.faqHeading,
            style: AppTypography.sectionTitle.copyWith(
              color: colors.inkPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: Text(
                    faq.question,
                    style: AppTypography.bodySemiBold.copyWith(
                      color: colors.inkPrimary,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.none,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  children: [
                    Text(
                      faq.answer,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.inkSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
