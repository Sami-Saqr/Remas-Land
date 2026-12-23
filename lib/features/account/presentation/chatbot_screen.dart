import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Remo AI chatbot screen matching Figma node 251:4711.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMsg> _messages = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final isAr = context.isArabic;
      _messages.add(
        _ChatMsg(
          isUser: false,
          text: isAr
              ? 'أهلاً بك، أنا ريمو مساعدك للألبان الطازجة. اسألني أي شيء عن منتجاتنا أو جودتها أو طلبك!'
              : 'Hi! I am Remo, your dairy assistant. Ask me anything about our products, freshness, or your order.',
        ),
      );
    }
  }

  List<String> _quickReplies(bool isAr) => isAr
      ? const [
          'موعد التوصيل؟',
          'هل المنتجات طازجة؟',
          'تتبع طلبي',
        ]
      : const [
          'Delivery time?',
          'Is it fresh ?',
          'Track my order',
        ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    _controller.clear();
    final isAr = context.isArabic;
    final lower = text.toLowerCase();

    final String reply;
    if (lower.contains('delivery') ||
        lower.contains('time') ||
        text.contains('توصيل') ||
        text.contains('موعد')) {
      reply = isAr
          ? 'الطلبات المقدمة قبل الساعة ٤ عصراً تصل في نفس اليوم ضمن الفترة الزمنية المبردة التي تختارها!'
          : 'Orders placed before 4 PM arrive the same day in your selected 2-hour cold-chain slot!';
    } else if (lower.contains('fresh') || text.contains('طازج')) {
      reply = isAr
          ? 'نعم بالتأكيد! تُعبأ جميع منتجاتنا في الساعة ٥ صباحاً وتُحفظ مبردة بين ٢ و٦ درجات مئوية حتى باب منزلك.'
          : 'Yes! All our milk and cheeses are bottled at 5 AM and kept at 2–6°C all the way to your door.';
    } else if (lower.contains('track') ||
        lower.contains('order') ||
        text.contains('تتبع') ||
        text.contains('طلب')) {
      reply = isAr
          ? 'يمكنك تتبع حالة التوصيل مباشرة في أي وقت من خلال: الملف الشخصي ← طلباتي.'
          : 'You can track your live delivery status anytime from Profile -> Orders.';
    } else {
      reply = isAr
          ? 'شكراً لسؤالك! ننصحك اليوم بتجربة باقة اللايت والصحي الطازجة من مزارع ريماس لاند.'
          : 'Thanks for asking! Our fresh dairy team recommends trying our Light & Healthy Bundle today.';
    }

    setState(() {
      _messages.add(_ChatMsg(isUser: true, text: text));
      _messages.add(_ChatMsg(isUser: false, text: reply));
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 20, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        isAr
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        size: 26,
                        color:
                            isDark ? colors.inkPrimary : AppColors.authGreen500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.authGreen500,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      AppAssets.cowMascot,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'اسأل ريمو' : 'Ask Remo',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                      Text(
                        isAr ? 'متصل الآن' : 'Online',
                        style: AppTypography.micro.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.figmaSuccessGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Messages + Quick replies
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                children: [
                  for (final msg in _messages) ...[
                    _ChatBubbleRow(message: msg),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickReplies(isAr).map((label) {
                      return GestureDetector(
                        onTap: () => _sendMessage(label),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colors.surface
                                : AppColors.onPrimary,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.authGreen200
                                  .withValues(alpha: 0.7),
                              width: 0.7,
                            ),
                          ),
                          child: Text(
                            label,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11.5,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.inkPureBlack,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            // Bottom composer
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? colors.border : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      alignment: AlignmentDirectional.centerStart,
                      child: TextField(
                        controller: _controller,
                        onSubmitted: _sendMessage,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: context.strings.chatbotHint,
                          hintStyle: AppTypography.caption.copyWith(
                            fontSize: 12,
                            color: AppColors.authGreen200,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _sendMessage(_controller.text),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.authGreen500,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isAr
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 20,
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
    );
  }
}

class _ChatMsg {
  const _ChatMsg({required this.isUser, required this.text});

  final bool isUser;
  final String text;
}

class _ChatBubbleRow extends StatelessWidget {
  const _ChatBubbleRow({required this.message});

  final _ChatMsg message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    if (message.isUser) {
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.authGreen500,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(14),
              topEnd: Radius.circular(14),
              bottomStart: Radius.circular(14),
              bottomEnd: Radius.circular(4),
            ),
          ),
          child: Text(
            message.text,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              height: 1.4,
              color: AppColors.authGreen100,
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isDark ? colors.surfaceTint : AppColors.figmaCardBg,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(4),
          child: Image.asset(AppAssets.cowMascot, fit: BoxFit.contain),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? colors.surface : AppColors.onPrimary,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(4),
                topEnd: Radius.circular(14),
                bottomStart: Radius.circular(14),
                bottomEnd: Radius.circular(14),
              ),
              border: Border.all(
                color: AppColors.authGreen200.withValues(alpha: 0.4),
                width: 0.7,
              ),
            ),
            child: Text(
              message.text,
              style: AppTypography.caption.copyWith(
                fontSize: 12,
                height: 1.4,
                color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
