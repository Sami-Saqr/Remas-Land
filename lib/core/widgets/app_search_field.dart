import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';

/// Continuously types and erases a list of placeholder phrases in a loop.
class TypewriterHintText extends StatefulWidget {
  const TypewriterHintText({
    required this.phrases,
    required this.style,
    super.key,
  });

  final List<String> phrases;
  final TextStyle style;

  @override
  State<TypewriterHintText> createState() => _TypewriterHintTextState();
}

class _TypewriterHintTextState extends State<TypewriterHintText> {
  static const Duration _typeDelay = Duration(milliseconds: 75);
  static const Duration _deleteDelay = Duration(milliseconds: 45);
  static const Duration _holdFullDelay = Duration(milliseconds: 1300);
  static const Duration _holdEmptyDelay = Duration(milliseconds: 300);

  Timer? _timer;
  int _phraseIndex = 0;
  int _charCount = 0;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    if (widget.phrases.isNotEmpty) {
      _scheduleNext(_typeDelay);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scheduleNext(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, _step);
  }

  void _step() {
    if (!mounted || widget.phrases.isEmpty) return;

    final currentPhrase = widget.phrases[_phraseIndex % widget.phrases.length];

    setState(() {
      if (!_isDeleting) {
        if (_charCount < currentPhrase.length) {
          _charCount++;
          _scheduleNext(
            _charCount == currentPhrase.length ? _holdFullDelay : _typeDelay,
          );
        } else {
          _isDeleting = true;
          _scheduleNext(_deleteDelay);
        }
      } else {
        if (_charCount > 0) {
          _charCount--;
          _scheduleNext(_charCount == 0 ? _holdEmptyDelay : _deleteDelay);
        } else {
          _isDeleting = false;
          _phraseIndex = (_phraseIndex + 1) % widget.phrases.length;
          _scheduleNext(_typeDelay);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.phrases.isEmpty) return const SizedBox.shrink();

    final currentPhrase = widget.phrases[_phraseIndex % widget.phrases.length];
    final safeCount = _charCount.clamp(0, currentPhrase.length);
    final visibleText = currentPhrase.substring(0, safeCount);

    return Text(
      '$visibleText|',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: widget.style,
    );
  }
}

/// Reusable pill-shaped search input matching Search & Discover and Category Products Page.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.controller,
    required this.hintText,
    this.animatedHints,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.height = AppSpacing.searchBarHeight,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final List<String>? animatedHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final double height;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useAnimatedHint = animatedHints != null && animatedHints!.isNotEmpty;
    final hintStyle = AppTypography.bodyMedium.copyWith(
      color: isDark ? AppColors.darkInkSecondary : AppColors.inkMuted,
    );

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceTint : AppColors.surfaceTint,
        borderRadius: AppRadii.radiusPill,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.iconSearchInput,
            width: 16,
            height: 16,
            colorFilter: isDark
                ? const ColorFilter.mode(
                    AppColors.darkInkSecondary,
                    BlendMode.srcIn,
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                if (useAnimatedHint)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      if (value.text.isNotEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IgnorePointer(
                        child: TypewriterHintText(
                          phrases: animatedHints!,
                          style: hintStyle,
                        ),
                      );
                    },
                  ),
                TextField(
                  controller: controller,
                  autofocus: autofocus,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: useAnimatedHint ? null : hintText,
                    hintStyle: hintStyle,
                  ),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return GestureDetector(
                onTap: () {
                  controller.clear();
                  onClear?.call();
                  onChanged?.call('');
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: SvgPicture.asset(
                    AppAssets.iconClearCircle,
                    width: 15,
                    height: 15,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
