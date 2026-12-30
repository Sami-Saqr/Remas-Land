/// Customer support contact form screen with topic selector and hotline/email
/// contact channels.
///
/// State: pre-fills name & email from [AccountBloc].
/// Edit form fields and contact channels card in `contact_us_widgets.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/account/presentation/widgets/contact_us_widgets.dart';

/// Contact Us screen matching Figma node 268:4589.
class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  static const List<String> _topics = [
    'Order Issue',
    'Payment',
    'Product',
    'Something else',
  ];

  String _topicLabel(String topic, bool isAr) {
    if (!isAr) return topic;
    return switch (topic) {
      'Order Issue' => 'مشكلة في الطلب',
      'Payment' => 'الدفع',
      'Product' => 'المنتج',
      _ => 'موضوع آخر',
    };
  }

  String _selectedTopic = _topics.first;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final accountState = context.read<AccountBloc>().state;
    _nameController = TextEditingController(
      text: accountState.profile?.fullName ?? '',
    );
    _emailController = TextEditingController(
      text: accountState.email.isNotEmpty
          ? accountState.email
          : 'example@example.com',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    final isAr = context.isArabic;
    final topicLabel = _topicLabel(_selectedTopic, isAr);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr
              ? 'تم إرسال رسالتك بخصوص «$topicLabel». سنرد عليك خلال يوم عمل واحد.'
              : 'Message sent regarding $_selectedTopic. We will reply within one working day.',
        ),
      ),
    );
    _messageController.clear();
  }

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
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'تواصل معنا' : 'Contact Us',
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
                          ? 'نرد عليك خلال يوم عمل واحد'
                          : 'We reply within one working day',
                      style: AppTypography.micro.copyWith(
                        fontSize: 10.5,
                        color: isDark
                            ? colors.inkMuted
                            : AppColors.authGreen300,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr ? 'ما هو موضوع رسالتك؟' : 'What is this about?',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.authGreen300,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _topics.map((topic) {
                          final selected = _selectedTopic == topic;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedTopic = topic),
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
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
                                  _topicLabel(topic, isAr),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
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
                    ContactFieldWidget(
                      label: isAr ? 'الاسم' : 'Name',
                      controller: _nameController,
                      hint: context.strings.yourNameHint,
                    ),
                    const SizedBox(height: 12),
                    ContactFieldWidget(
                      label: context.strings.emailAddressLabel,
                      controller: _emailController,
                      hint: 'example@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    ContactFieldWidget(
                      label: isAr ? 'الرسالة' : 'Message',
                      controller: _messageController,
                      hint: isAr
                          ? 'أخبرنا بما حدث وسنساعدك فوراً...'
                          : 'Tell us what happen and we will sort it out....',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isAr ? 'طرق أخرى للتواصل معنا' : 'Other Ways To Reach Us',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 14,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const ContactOtherWaysCardWidget(),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _send,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr ? 'إرسال الرسالة' : 'Send Message',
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
