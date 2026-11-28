import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Interactive Remas Land dairy assistant chatbot screen.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final List<({String text, bool isUser})> _messages = [
    (
      text:
          'Hello! I am the Remas Land Dairy Assistant. Ask me about fresh milk, artisan cheese, offers, or delivery!',
      isUser: false,
    ),
  ];

  static const List<String> _quickPrompts = [
    'Today\'s offers?',
    'Delivery hours?',
    'Best fresh cheese?',
    'Track my order',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final reply = _generateReply(trimmed);
    setState(() {
      _messages.add((text: trimmed, isUser: true));
      _messages.add((text: reply, isUser: false));
    });
    _inputCtrl.clear();
  }

  String _generateReply(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('offer') || lower.contains('promo')) {
      return 'You can check all active discounts in the "New Offers" section on Home or use code REMAS10 in your Cart!';
    }
    if (lower.contains('deliver') || lower.contains('hour')) {
      return 'We deliver daily in chilled vans from 6:00 AM to 10:00 PM across Cairo & Giza.';
    }
    if (lower.contains('cheese')) {
      return 'Our top-rated cheeses are Aged Rumi Cheese, Domty Feta, and Baladi Qishta — all farm fresh!';
    }
    if (lower.contains('order') || lower.contains('track')) {
      return 'You can view all your recent and active orders anytime under Profile → My Orders.';
    }
    return 'Thanks for reaching out! Browse our Categories tab for fresh milk, yogurt, cheese, and Egyptian Qashtouta.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Remas Chatbot'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment:
                      msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 290),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkSurface
                              : AppColors.surfaceTint),
                      borderRadius: AppRadii.radiusLg,
                    ),
                    child: Text(
                      msg.text,
                      style: AppTypography.bodyMedium.copyWith(
                        color: msg.isUser
                            ? AppColors.onPrimary
                            : (isDark
                                ? AppColors.darkInkPrimary
                                : AppColors.inkPrimary),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final prompt = _quickPrompts[index];
                return ActionChip(
                  label: Text(prompt, style: AppTypography.caption),
                  onPressed: () => _sendMessage(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              MediaQuery.paddingOf(context).bottom + 92,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ask Remas Assistant...',
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurface
                          : AppColors.surfaceTint,
                      border: OutlineInputBorder(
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
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: AppColors.onPrimary),
                    onPressed: () => _sendMessage(_inputCtrl.text),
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
