/// Modern top-of-screen floating toast notification (replaces bottom SnackBars
/// for quick feedback such as "Added to cart").
///
/// Edit visual styling (colors, padding, radius, duration, animation) here.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Semantic tone for [AppTopToast].
enum AppTopToastType { success, info, error }

/// Displays a sleek floating notification banner at the top of the app.
abstract final class AppTopToast {
  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  /// Default visible duration before auto-dismissing.
  static const Duration defaultDuration = Duration(milliseconds: 2000);

  /// Shows a top floating toast with [message]. Any currently visible toast is
  /// replaced immediately so rapid taps never stack.
  static void show(
    BuildContext context, {
    required String message,
    AppTopToastType type = AppTopToastType.success,
    IconData? icon,
    Duration duration = defaultDuration,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToastBanner(
        message: message,
        type: type,
        icon: icon,
        onDismissed: () {
          if (_activeEntry == entry) {
            dismiss();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(duration, dismiss);
  }

  /// Immediately removes any active top toast.
  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}

class _TopToastBanner extends StatefulWidget {
  const _TopToastBanner({
    required this.message,
    required this.type,
    required this.onDismissed,
    this.icon,
  });

  final String message;
  final AppTopToastType type;
  final IconData? icon;
  final VoidCallback onDismissed;

  @override
  State<_TopToastBanner> createState() => _TopToastBannerState();
}

class _TopToastBannerState extends State<_TopToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final topInset = MediaQuery.paddingOf(context).top;

    final (accentColor, defaultIcon) = switch (widget.type) {
      AppTopToastType.success => (
        AppColors.figmaSuccessGreen,
        Icons.check_circle_rounded,
      ),
      AppTopToastType.info => (
        AppColors.authGreen500,
        Icons.info_outline_rounded,
      ),
      AppTopToastType.error => (
        AppColors.authForgotRed,
        Icons.error_outline_rounded,
      ),
    };

    final bgColor = isDark ? colors.surface : AppColors.authGreen500;
    final borderColor = isDark
        ? colors.border
        : AppColors.onPrimary.withValues(alpha: 0.14);

    return Positioned(
      top: topInset + 10,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Dismissible(
          key: ValueKey(widget.message),
          direction: DismissDirection.up,
          onDismissed: (_) => widget.onDismissed(),
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.inkPureBlack.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            widget.icon ?? defaultIcon,
                            size: 18,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            widget.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
