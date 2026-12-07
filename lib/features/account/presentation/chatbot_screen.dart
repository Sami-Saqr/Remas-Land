import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Interactive Remas Land dairy assistant chatbot screen.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final List<({String? text, bool isUser, bool isGreeting})> _messages = [
    (text: null, isUser: false, isGreeting: true),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final reply = context.strings.chatbotReply(trimmed);
    setState(() {
      _messages.add((text: trimmed, isUser: true, isGreeting: false));
      _messages.add((text: reply, isUser: false, isGreeting: false));
    });
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final quickPrompts = strings.chatbotQuickPrompts;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.chatbotTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: AppSpacing.cardPaddingLg,
              itemCount: _messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final text = message.isGreeting
                    ? strings.chatbotGreeting
                    : (message.text ?? '');
                return Align(
                  alignment: message.isUser
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 290),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? colors.brandPrimary
                          : colors.surfaceTint,
                      borderRadius: AppRadii.radiusLg,
                    ),
                    child: Text(
                      text,
                      style: AppTypography.bodyMedium.copyWith(
                        color: message.isUser
                            ? AppColors.onPrimary
                            : colors.inkPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: AppSpacing.iconCircleLg,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screenHorizontal,
              itemCount: quickPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final prompt = quickPrompts[index];
                return ActionChip(
                  backgroundColor: colors.surface,
                  side: BorderSide(color: colors.border),
                  label: Text(
                    prompt,
                    style: AppTypography.caption.copyWith(
                      color: colors.inkPrimary,
                    ),
                  ),
                  onPressed: () => _sendMessage(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.none,
              AppSpacing.lg,
              MediaQuery.paddingOf(context).bottom + AppSpacing.fabClearance,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.inkPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: strings.chatbotHint,
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        color: colors.inkMuted,
                      ),
                      filled: true,
                      fillColor: colors.surfaceTint,
                      border: const OutlineInputBorder(
                        borderRadius: AppRadii.radiusPill,
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                CircleAvatar(
                  backgroundColor: colors.brandPrimary,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: AppColors.onPrimary),
                    onPressed: () => _sendMessage(_inputController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
