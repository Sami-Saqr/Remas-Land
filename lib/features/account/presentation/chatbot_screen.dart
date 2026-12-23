import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';

/// Remo AI chatbot screen matching Figma node 251:4711.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMsg> _messages = [
    const _ChatMsg(
      isUser: false,
      text:
          'Hi Ahmed, I am Remo, your dairy assistant. Ask me anything about our products , freshness or your order',
    ),
    const _ChatMsg(
      isUser: true,
      text:
          "Need a hand with your order or choosing a dairy favorite? I'm here to help.",
    ),
    const _ChatMsg(
      isUser: false,
      text:
          "Need a hand with your order or choosing a dairy favorite? I'm here to help.",
    ),
  ];

  static const List<String> _quickReplies = [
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

    final reply = switch (text.toLowerCase()) {
      final s when s.contains('delivery') || s.contains('time') =>
        'Orders placed before 4 PM arrive the same day in your selected 2-hour cold-chain slot!',
      final s when s.contains('fresh') =>
        'Yes! All our milk and cheeses are bottled at 5 AM and kept at 2–6°C all the way to your door.',
      final s when s.contains('track') || s.contains('order') =>
        'You can track your live delivery status anytime from Profile -> Orders.',
      _ =>
        'Thanks for asking! Our fresh dairy team recommends trying our Light & Healthy Bundle today.',
    };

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
                        Icons.chevron_left_rounded,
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
                        'Ask Remo',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                      Text(
                        'Online',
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
                    children: _quickReplies.map((label) {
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
                      alignment: Alignment.centerLeft,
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
                          hintText: 'Type your Question....',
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
                      child: const Icon(
                        Icons.arrow_forward_rounded,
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
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(4),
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
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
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
