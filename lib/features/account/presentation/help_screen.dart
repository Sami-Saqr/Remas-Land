import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// Help & FAQs screen with expandable answers about delivery, cold chain, and orders.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'How fast is Remas Land morning delivery?',
      a: 'Orders placed before 11 PM are delivered fresh the next morning between 6 AM and 10 AM in chilled insulated vans.',
    ),
    (
      q: 'How do you guarantee cold-chain freshness?',
      a: 'Every dairy order is packed with food-grade thermal liners and ice packs at 2°C–4°C from farm to doorstep.',
    ),
    (
      q: 'Can I order products by weight or count?',
      a: 'Yes! On any product details page, you can select your preferred weight (250g, 500g, 1kg, 2kg) as well as item count.',
    ),
    (
      q: 'How do I change my delivery destination?',
      a: 'Tap "Deliver to" in the Home header or visit Settings → Delivery Address to add or switch your destination anytime.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Help & FAQs'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const Text('Frequently Asked Questions',
              style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          ..._faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: Text(faq.q, style: AppTypography.bodySemiBold),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  children: [
                    Text(
                      faq.a,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.inkSecondary,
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
