import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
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
    final isAr = context.isArabic;
    final isTerms = type == LegalDocumentType.terms;

    final title = isTerms
        ? (isAr ? 'الشروط والأحكام' : 'Terms & Conditions')
        : (isAr ? 'سياسة الخصوصية' : 'Privacy Policy');
    final intro = isTerms
        ? (isAr
              ? 'مرحباً بك في ريماس لاند! باستخدامك تطبيقنا، فإنك توافق على الشروط والأحكام التالية. يرجى قراءتها بعناية قبل استخدام خدماتنا.'
              : 'Welcome to Remas Land! By using our mobile application, you agree to the following Terms & Conditions. Please read them carefully before using our services.')
        : (isAr
              ? 'في ريماس لاند، نقدر خصوصيتك ونلتزم بحماية معلوماتك الشخصية. توضح سياسة الخصوصية هذه كيفية جمع معلوماتك واستخدامها وتخزينها وحمايتها عند استخدام تطبيقنا.'
              : 'At Remas Land, we value your privacy and are committed to protecting your personal information. This Privacy Policy explains how we collect, use, store, and protect your information when you use our mobile application.');
    final sections = isTerms
        ? (isAr ? _termsSectionsAr : _termsSectionsEn)
        : (isAr ? _privacySectionsAr : _privacySectionsEn);
    final closing = isTerms
        ? (isAr
              ? 'شكراً لاختيارك ريماس لاند!'
              : 'Thank you for choosing Remas Land!')
        : (isAr
              ? 'شكراً لثقتك في ريماس لاند!'
              : 'Thank you for trusting Remas Land!');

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
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isAr ? 'آخر تحديث: ديسمبر ٢٠٢٦' : 'Last Update: Dec 2026',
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
                      height: 1.6,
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
                          height: 1.55,
                          color: isDark
                              ? colors.inkSecondary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                    ],
                    for (final b in sec.bullets)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 3,
                          start: 6,
                        ),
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
                                  height: 1.55,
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
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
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

const List<_LegalSection> _termsSectionsAr = [
  _LegalSection(
    heading: '١. تسجيل الحساب',
    bullets: [
      'يجب تقديم معلومات دقيقة وكاملة عند إنشاء الحساب.',
      'أنت مسؤول عن الحفاظ على سرية بيانات تسجيل الدخول الخاصة بك.',
      'يرجى تحديث معلومات حسابك عند الحاجة.',
    ],
  ),
  _LegalSection(
    heading: '٢. المنتجات والأسعار',
    bullets: [
      'جميع المنتجات تخضع لتوفرها في المخزون.',
      'صور المنتجات لأغراض التوضيح وقد تختلف قليلاً عن المنتج الفعلي.',
      'قد تتغير الأسعار والعروض دون إشعار مسبق.',
      'يتم عرض جميع الأسعار قبل تأكيد طلبك.',
    ],
  ),
  _LegalSection(
    heading: '٣. الطلبات والمدفوعات',
    bullets: [
      'يرجى مراجعة طلبك بعناية قبل إتمام الشراء.',
      'الطلبات تخضع للتأكيد وتوفر المنتجات.',
      'يتم عرض طرق الدفع المتاحة عند إتمام الطلب.',
      'تحتفظ ريماس لاند بالحق في إلغاء الطلبات في حالة نفاد المخزون أو أخطاء التسعير مع إشعار مناسب.',
    ],
  ),
  _LegalSection(
    heading: '٤. سياسة التوصيل',
    bullets: [
      'خدمات التوصيل متاحة في مناطق مختارة داخل القاهرة والجيزة.',
      'قد تختلف أوقات التوصيل المتوقعة حسب الموقع وتوفر الطلب.',
      'يجب على العملاء تقديم عنوان توصيل ومعلومات اتصال دقيقة.',
      'يتم عرض أي رسوم توصيل إضافية قبل إتمام الطلب.',
    ],
  ),
  _LegalSection(
    heading: '٥. الاسترجاع والاسترداد',
    bullets: [
      'يمكن للعملاء طلب المساعدة في حالة المنتجات التالفة أو الخاطئة أو الناقصة.',
      'تخضع طلبات الاسترجاع والاسترداد لسياسة الشركة المعمول بها.',
      'يرجى التواصل مع خدمة العملاء للإبلاغ عن أي مشكلة في طلبك.',
    ],
  ),
  _LegalSection(
    heading: '٦. مسؤوليات المستخدم',
    bullets: [
      'استخدام التطبيق للأغراض المشروعة فقط.',
      'عدم تقديم معلومات غير صحيحة أو إساءة استخدام المنصة.',
      'عدم محاولة التدخل في أمان التطبيق أو وظائفه.',
    ],
  ),
  _LegalSection(
    heading: '٧. الخصوصية والمعلومات الشخصية',
    bullets: [
      'يتم التعامل مع معلوماتك الشخصية وفقاً لسياسة الخصوصية الخاصة بنا.',
      'نستخدم المعلومات ذات الصلة لمعالجة الطلبات وترتيب التوصيل وتحسين خدماتنا.',
    ],
  ),
  _LegalSection(
    heading: '٨. تعديل الشروط',
    paragraph: 'قد تقوم ريماس لاند بتحديث هذه الشروط والأحكام من وقت لآخر، ويتم نشر أي تحديثات داخل التطبيق.',
  ),
  _LegalSection(
    heading: '٩. تواصل معنا',
    paragraph: 'إذا كان لديك أي استفسارات حول هذه الشروط والأحكام، يرجى التواصل مع فريق دعم العملاء عبر التطبيق.',
  ),
];

const List<_LegalSection> _privacySectionsAr = [
  _LegalSection(
    heading: '١. المعلومات التي نجمعها',
    paragraph: 'عند استخدام تطبيقنا، قد نجمع المعلومات التالية:',
    bullets: [
      'المعلومات الشخصية: الاسم، البريد الإلكتروني، ورقم الهاتف.',
      'معلومات التوصيل: عنوان التوصيل وتفاصيل الموقع.',
      'معلومات الحساب: بيانات تسجيل الدخول وتفضيلات الحساب.',
      'معلومات الطلبات: سجل المشتريات والمنتجات المختارة وتفاصيل الطلب.',
      'المعلومات التقنية: معلومات الجهاز وبيانات استخدام التطبيق.',
    ],
  ),
  _LegalSection(
    heading: '٢. كيف نستخدم معلوماتك',
    paragraph: 'نستخدم معلوماتك من أجل:',
    bullets: [
      'إنشاء وإدارة حسابك.',
      'معالجة وتوصيل طلباتك.',
      'إرسال تحديثات الطلبات وإشعارات التوصيل.',
      'تقديم الدعم الفني وخدمة العملاء.',
      'تحسين منتجاتنا وتجربة استخدام التطبيق.',
      'إرسال العروض الترويجية والتحديثات حيثما يُسمح بذلك.',
    ],
  ),
  _LegalSection(
    heading: '٣. مشاركة المعلومات',
    paragraph: 'لا تقوم ريماس لاند ببيع معلوماتك الشخصية.\nقد نشارك المعلومات الضرورية مع مزودي خدمات موثوقين لمعالجة المدفوعات أو ترتيب التوصيل أو تقديم الدعم الفني.',
  ),
  _LegalSection(
    heading: '٤. أمان البيانات',
    paragraph: 'نتخذ إجراءات تقنية وتنظيمية معقولة لحماية معلوماتك الشخصية من الوصول غير المصرح به أو الفقدان أو سوء الاستخدام.',
  ),
  _LegalSection(
    heading: '٥. معلومات الموقع الجغرافي',
    paragraph: 'بإذنك، قد نصل إلى موقعك لتحديد مناطق التوصيل وتقديم خدمة توصيل أدق. يمكنك إدارة أذونات الموقع من إعدادات جهازك.',
  ),
  _LegalSection(
    heading: '٦. ملفات تعريف الارتباط وتقنيات التتبع',
    paragraph: 'قد نستخدم تقنيات مشابهة لفهم كيفية تفاعل المستخدمين مع التطبيق وتحسين أدائه.',
  ),
  _LegalSection(
    heading: '٧. حقوق الخصوصية الخاصة بك',
    paragraph: 'وفقاً للقوانين المعمول بها، قد يحق لك:',
    bullets: [
      'الوصول إلى معلوماتك الشخصية.',
      'طلب تصحيح المعلومات غير الدقيقة.',
      'طلب حذف معلوماتك الشخصية.',
      'سحب الموافقة وإدارة تفضيلات التواصل.',
    ],
  ),
  _LegalSection(
    heading: '٨. الاحتفاظ بالبيانات',
    paragraph: 'نحتفظ بمعلوماتك الشخصية فقط للمدة اللازمة لتقديم خدماتنا والوفاء بالالتزامات القانونية.',
  ),
  _LegalSection(
    heading: '٩. خصوصية الأطفال',
    paragraph: 'تطبيقنا غير مخصص للأطفال دون سن ١٨ عاماً لإنشاء حسابات مستقلة دون إذن مناسب.',
  ),
  _LegalSection(
    heading: '١٠. التغييرات على سياسة الخصوصية',
    paragraph: 'قد نقوم بتحديث سياسة الخصوصية من وقت لآخر وسيتم نشر أي تحديث داخل التطبيق.',
  ),
  _LegalSection(
    heading: '١١. تواصل معنا',
    paragraph: 'إذا كان لديك أي استفسارات حول سياسة الخصوصية، يرجى التواصل مع فريق دعم ريماس لاند عبر التطبيق.',
  ),
];

const List<_LegalSection> _termsSectionsEn = [
  _LegalSection(
    heading: '1. Account Registration',
    bullets: [
      'You must provide accurate and complete information when creating an account.',
      'You are responsible for keeping your login credentials secure.',
    ],
  ),
  _LegalSection(
    heading: '2. Products & Pricing',
    bullets: [
      'All products are subject to availability.',
      'All prices will be displayed before confirming your order.',
    ],
  ),
  _LegalSection(
    heading: '3. Delivery & Returns',
    bullets: [
      'Delivery services are available in selected areas of Cairo and Giza.',
      'Please contact customer support to report any issues with your order.',
    ],
  ),
];

const List<_LegalSection> _privacySectionsEn = [
  _LegalSection(
    heading: '1. Information We Collect',
    paragraph: 'We collect account, order, and delivery information to serve you better.',
  ),
  _LegalSection(
    heading: '2. Data Security',
    paragraph: 'Remas Land does not sell your personal information and protects it with reasonable measures.',
  ),
];
