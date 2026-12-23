import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/widgets.dart';

enum LegalDocumentType { terms, privacy }

/// Terms & Conditions (Figma 281:5535) and Privacy Policy (Figma 281:5623).
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({required this.type, super.key});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isTerms = type == LegalDocumentType.terms;

    final title = isTerms ? 'Terms & Conditions' : 'Privacy Policy';
    final intro = isTerms
        ? 'Welcome to Remas Land! By using our mobile application, you agree to the following Terms & Conditions. Please read them carefully before using our services.'
        : 'At Remas Land, we value your privacy and are committed to protecting your personal information. This Privacy Policy explains how we collect, use, store, and protect your information when you use our mobile application.';
    final sections = isTerms ? _termsSections : _privacySections;
    final closing = isTerms
        ? 'Thank you for choosing Remas Land!'
        : 'Thank you for trusting Remas Land!';

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 36),
                children: [
                  Text(
                    title,
                    style: AppTypography.sectionTitle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last Update: Dec 2026',
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      color: isDark ? colors.inkMuted : AppColors.authGreen300,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    intro,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.5,
                      color: isDark
                          ? colors.inkSecondary
                          : AppColors.inkPureBlack,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final sec in sections) ...[
                    Text(
                      sec.heading,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    if (sec.paragraph != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        sec.paragraph!,
                        style: AppTypography.caption.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                          color: isDark
                              ? colors.inkSecondary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                    ],
                    for (final b in sec.bullets)
                      Padding(
                        padding: const EdgeInsets.only(top: 3, left: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '• ',
                              style: AppTypography.caption.copyWith(
                                fontSize: 11.5,
                                color: isDark
                                    ? colors.inkSecondary
                                    : AppColors.inkPureBlack,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                b,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11.5,
                                  height: 1.45,
                                  color: isDark
                                      ? colors.inkSecondary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    closing,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color:
                          isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection({
    required this.heading,
    this.paragraph,
    this.bullets = const [],
  });

  final String heading;
  final String? paragraph;
  final List<String> bullets;
}

const List<_LegalSection> _termsSections = [
  _LegalSection(
    heading: '1. Account Registration',
    bullets: [
      'You must provide accurate and complete information when creating an account.',
      'You are responsible for keeping your login credentials secure.',
      'Please update your account information whenever necessary.',
    ],
  ),
  _LegalSection(
    heading: '2. Products & Pricing',
    bullets: [
      'All products are subject to availability.',
      'Product images are for illustrative purposes and may slightly differ from the actual products.',
      'Prices and offers may change without prior notice.',
      'All prices will be displayed before confirming your order.',
    ],
  ),
  _LegalSection(
    heading: '3. Orders & Payments',
    bullets: [
      'Please review your order carefully before completing your purchase.',
      'Orders are subject to confirmation and product availability.',
      'Available payment methods will be displayed during checkout.',
      'Remas Land reserves the right to cancel orders in case of stock issues or pricing errors, with appropriate notification.',
    ],
  ),
  _LegalSection(
    heading: '4. Delivery Policy',
    bullets: [
      'Delivery services are available in selected areas of Cairo and Giza.',
      'Estimated delivery times may vary depending on location and order availability.',
      'Customers must provide an accurate delivery address and contact information.',
      'Additional delivery charges, if applicable, will be displayed before checkout.',
    ],
  ),
  _LegalSection(
    heading: '5. Returns & Refunds',
    bullets: [
      'Customers can request assistance with damaged, incorrect, or missing products.',
      'Return and refund requests are subject to the applicable company policy.',
      'Please contact customer support to report any issues with your order.',
    ],
  ),
  _LegalSection(
    heading: '6. User Responsibilities',
    bullets: [
      'Use the application for lawful purposes only.',
      'Do not provide false information or misuse the platform.',
      "Do not attempt to interfere with the application's security or functionality.",
    ],
  ),
  _LegalSection(
    heading: '7. Privacy & Personal Information',
    bullets: [
      'Your personal information will be handled according to our Privacy Policy.',
      'We use relevant information to process orders, arrange deliveries, and improve our services.',
    ],
  ),
  _LegalSection(
    heading: '8. Changes to Terms',
    paragraph:
        'Remas Land may update these Terms & Conditions from time to time. Any changes will be published within the application.',
  ),
  _LegalSection(
    heading: '9. Contact Us',
    paragraph:
        'If you have any questions or concerns regarding these Terms & Conditions, please contact our customer support team through the application.',
  ),
];

const List<_LegalSection> _privacySections = [
  _LegalSection(
    heading: '1. Information We Collect',
    paragraph:
        'When you use our application, we may collect the following information:',
    bullets: [
      'Personal Information: Your name, email address, and phone number.',
      'Delivery Information: Your delivery address and location details.',
      'Account Information: Your login credentials and account preferences.',
      'Order Information: Your purchase history, selected products, and order details.',
      'Technical Information: Device information and application usage data.',
    ],
  ),
  _LegalSection(
    heading: '2. How We Use Your Information',
    paragraph: 'We use your information to:',
    bullets: [
      'Create and manage your account.',
      'Process and deliver your orders.',
      'Communicate order updates and delivery notifications.',
      'Provide customer support.',
      'Improve our products and application experience.',
      'Send promotional offers and updates where permitted.',
    ],
  ),
  _LegalSection(
    heading: '3. Information Sharing',
    paragraph:
        'Remas Land does not sell your personal information.\nWe may share relevant information with trusted service providers when necessary to process payments, arrange deliveries, or provide technical support.',
  ),
  _LegalSection(
    heading: '4. Data Security',
    paragraph:
        'We take reasonable technical and organizational measures to protect your personal information against unauthorized access, loss, misuse, or disclosure.\nHowever, no digital platform can guarantee complete security.',
  ),
  _LegalSection(
    heading: '5. Location Information',
    paragraph:
        'With your permission, we may access your location to help identify delivery areas and provide more accurate delivery services.\nYou can manage location permissions through your device settings.',
  ),
  _LegalSection(
    heading: '6. Cookies & Tracking Technologies',
    paragraph:
        'We may use cookies or similar technologies to understand how users interact with our application and improve its performance and functionality.',
  ),
  _LegalSection(
    heading: '7. Your Privacy Rights',
    paragraph: 'Depending on applicable laws, you may have the right to:',
    bullets: [
      'Access your personal information.',
      'Request corrections to inaccurate information.',
      'Request deletion of your personal information.',
      'Withdraw consent where processing is based on consent.',
      'Manage your communication preferences.',
    ],
  ),
  _LegalSection(
    heading: '8. Data Retention',
    paragraph:
        'We retain your personal information only for as long as necessary to provide our services, fulfill legal obligations, and resolve disputes.',
  ),
  _LegalSection(
    heading: "9. Children's Privacy",
    paragraph:
        'Our application is not intended for children under the age of 18 to create independent accounts. We do not knowingly collect personal information from children without appropriate authorization.',
  ),
  _LegalSection(
    heading: '10. Changes to This Privacy Policy',
    paragraph:
        'We may update this Privacy Policy from time to time. Any updates will be published within the application, along with the revised effective date.',
  ),
  _LegalSection(
    heading: '11. Contact Us',
    paragraph:
        'If you have questions about this Privacy Policy or how your personal information is handled, please contact the Remas Land support team through our application.',
  ),
];
