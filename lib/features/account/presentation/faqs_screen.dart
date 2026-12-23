import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// FAQs screen matching Figma node 281:5304.
class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  static const List<String> _categories = ['All', 'Orders', 'Delivery', 'Payment'];

  static const List<_FaqItem> _allFaqs = [
    _FaqItem(
      category: 'Delivery',
      question: 'When will my order arrive?',
      answer:
          'Orders placed before 4 PM are delivered the same day. Inside the time slot you choose at checkout.',
    ),
    _FaqItem(
      category: 'Delivery',
      question: 'How is the milk kept cold?',
      answer:
          'All orders travel in refrigerated Remas Land vans maintained between 2°C and 6°C from our farm to your door.',
    ),
    _FaqItem(
      category: 'Payment',
      question: 'Can I pay cash on delivery?',
      answer:
          'Yes! You can pay cash on delivery or securely online with Visa or Mastercard.',
    ),
    _FaqItem(
      category: 'Orders',
      question: 'How do I return a product?',
      answer:
          'If any item arrives damaged or not fresh, contact us within 24 hours on 15446 for an immediate replacement or refund.',
    ),
    _FaqItem(
      category: 'Delivery',
      question: 'Do you deliver outside Cairo?',
      answer:
          'Yes, we deliver across Cairo, Giza, Alexandria, and major Delta cities with same-day cold-chain delivery.',
    ),
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  int _expandedIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final query = _searchController.text.trim().toLowerCase();

    final visible = _allFaqs.where((f) {
      final matchesCat =
          _selectedCategory == 'All' || f.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          f.question.toLowerCase().contains(query) ||
          f.answer.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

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
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How Can We Help?',
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? colors.authInputBg
                            : AppColors.authGreen200Bg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? colors.authInputBorder
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: isDark
                                ? colors.inkSecondary
                                : AppColors.authGreen300,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13,
                                color: isDark
                                    ? colors.inkPrimary
                                    : AppColors.authGreen500,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'search...',
                                hintStyle: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  color: AppColors.authGreen300,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final selected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _selectedCategory = cat;
                                _expandedIndex = 0;
                              }),
                              child: Container(
                                height: 34,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.authGreen500
                                      : (isDark
                                          ? colors.surface
                                          : AppColors.figmaCardBg),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  cat,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? AppColors.figmaBg
                                        : (isDark
                                            ? colors.inkPrimary
                                            : AppColors.authGreen500),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < visible.length; i++) ...[
                      _FaqAccordionCard(
                        item: visible[i],
                        expanded: _expandedIndex == i,
                        onTap: () => setState(
                          () => _expandedIndex = _expandedIndex == i ? -1 : i,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : AppColors.figmaCardBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Still need help?',
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 13.5,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.inkPureBlack,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Our team answers daily 9AM - 9 PM',
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10,
                                    color: isDark
                                        ? colors.inkMuted
                                        : AppColors.authGreen300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                context.push(AppConstants.routeContactUs),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.authGreen500,
                              foregroundColor: AppColors.figmaBg,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Contact us',
                              style: AppTypography.caption.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.figmaBg,
                              ),
                            ),
                          ),
                        ],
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

class _FaqItem {
  const _FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });

  final String category;
  final String question;
  final String answer;
}

class _FaqAccordionCard extends StatelessWidget {
  const _FaqAccordionCard({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final _FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : AppColors.onPrimary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? colors.border
                : AppColors.authGreen200.withValues(alpha: 0.6),
            width: 0.7,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 13,
                      color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                    ),
                  ),
                ),
                Icon(
                  expanded ? Icons.remove_rounded : Icons.add_rounded,
                  size: 20,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              Text(
                item.answer,
                style: AppTypography.micro.copyWith(
                  fontSize: 11,
                  height: 1.45,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
