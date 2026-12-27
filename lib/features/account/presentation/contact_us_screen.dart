import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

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
                    _ContactField(
                      label: isAr ? 'الاسم' : 'Name',
                      controller: _nameController,
                      hint: context.strings.yourNameHint,
                    ),
                    const SizedBox(height: 12),
                    _ContactField(
                      label: context.strings.emailAddressLabel,
                      controller: _emailController,
                      hint: 'example@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _ContactField(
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
                    Container(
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
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.authGreen200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 14,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.authGreen500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isAr ? 'اتصل بنا' : 'Call Us',
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? colors.inkPrimary
                                          : AppColors.authGreen500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '15446',
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 13,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.inkPureBlack,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  isAr
                                      ? Icons.chevron_left_rounded
                                      : Icons.chevron_right_rounded,
                                  size: 18,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: AppColors.authGreen200.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          ListTile(
                            leading: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 8,
                              ),
                              child: Text(
                                context.strings.emailAddressLabel,
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 12.5,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Info@remasland.com',
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 12.5,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.inkPureBlack,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  isAr
                                      ? Icons.chevron_left_rounded
                                      : Icons.chevron_right_rounded,
                                  size: 18,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ],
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

class _ContactField extends StatelessWidget {
  const _ContactField({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;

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
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: maxLines > 1 ? 12 : 4,
          ),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : AppColors.figmaCardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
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
                color: AppColors.authGreen200,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
