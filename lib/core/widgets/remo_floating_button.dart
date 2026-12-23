import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Floating Remo AI chatbot button matching Figma node 256:5218.
///
/// Tap opens the Remo AI chat screen; long-press / hold reveals the
/// "Ask Remo!" speech bubble tooltip smoothly.
class RemoFloatingButton extends StatefulWidget {
  const RemoFloatingButton({super.key});

  @override
  State<RemoFloatingButton> createState() => _RemoFloatingButtonState();
}

class _RemoFloatingButtonState extends State<RemoFloatingButton> {
  bool _showBubble = false;

  void _setBubbleVisible(bool visible) {
    if (_showBubble == visible) return;
    setState(() => _showBubble = visible);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _showBubble ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: AnimatedScale(
              scale: _showBubble ? 1.0 : 0.85,
              alignment: context.isArabic
                  ? Alignment.bottomLeft
                  : Alignment.bottomRight,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.authGreen500,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppShadows.shadowXs,
                      ),
                      child: Text(
                        context.isArabic ? 'اسأل ريمو!' : 'Ask Remo!',
                        style: AppTypography.micro.copyWith(
                          color: AppColors.authGreen50,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 14),
                      child: CustomPaint(
                        size: Size(10, 6),
                        painter: _BubblePointerPainter(
                          color: AppColors.authGreen500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => context.push(AppConstants.routeChat),
          onLongPressStart: (_) => _setBubbleVisible(true),
          onLongPressEnd: (_) => _setBubbleVisible(false),
          onLongPressCancel: () => _setBubbleVisible(false),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.authGreen500,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.authGreen500.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Image.asset(
              AppAssets.cowMascot,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  const _BubblePointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BubblePointerPainter oldDelegate) =>
      oldDelegate.color != color;
}
