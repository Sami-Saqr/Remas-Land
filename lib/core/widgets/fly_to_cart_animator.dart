/// GPU-composited "fly-to-cart" overlay animation that shrinks a product photo
/// and launches it in a smooth parabolic arc into the Cart icon in
/// [AppBottomNavBar], without rebuilding parent screens or hurting FPS.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';

/// Coordinates the fly-to-cart parabolic animation and Cart navbar bounce.
abstract final class FlyToCartAnimator {
  /// Attached to the Cart icon inside [AppBottomNavBar] to measure its exact
  /// on-screen center as the landing target.
  static final GlobalKey cartTargetKey = GlobalKey(
    debugLabel: 'nav_cart_target',
  );

  /// Incremented the instant a flying product lands in the Cart icon so
  /// [AppBottomNavBar] plays a brief springy bounce without rebuilding the bar.
  static final ValueNotifier<int> cartImpactTick = ValueNotifier<int>(0);

  static const int _maxConcurrentFlights = 4;
  static int _activeFlights = 0;

  /// Launches a flying thumbnail of [imageAsset] from [sourceKey] (or [context])
  /// into the Cart icon in [AppBottomNavBar].
  static void fly(
    BuildContext context, {
    required String imageAsset,
    GlobalKey? sourceKey,
    VoidCallback? onLanded,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) {
      cartImpactTick.value++;
      onLanded?.call();
      return;
    }
    if (_activeFlights >= _maxConcurrentFlights) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final sourceRect = _resolveRect(sourceKey?.currentContext ?? context);
    if (sourceRect == null) return;

    final targetCenter = _resolveTargetCenter(context);

    _activeFlights++;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingProductOverlay(
        imageAsset: imageAsset,
        sourceRect: sourceRect,
        targetCenter: targetCenter,
        onComplete: () {
          _activeFlights = math.max(0, _activeFlights - 1);
          entry.remove();
          cartImpactTick.value++;
          onLanded?.call();
        },
      ),
    );
    overlay.insert(entry);
  }

  static Rect? _resolveRect(BuildContext? ctx) {
    if (ctx == null) return null;
    final renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final origin = renderObject.localToGlobal(Offset.zero);
    return origin & renderObject.size;
  }

  static Offset _resolveTargetCenter(BuildContext context) {
    final targetRect = _resolveRect(cartTargetKey.currentContext);
    if (targetRect != null) return targetRect.center;

    // Fallback when bottom navbar is hidden (e.g. full-screen ProductDetail):
    // aim toward the Cart tab's position at the bottom of the screen.
    final size = MediaQuery.sizeOf(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final targetX = isRtl ? size.width * 0.36 : size.width * 0.64;
    return Offset(targetX, size.height - 44);
  }
}

class _FlyingProductOverlay extends StatefulWidget {
  const _FlyingProductOverlay({
    required this.imageAsset,
    required this.sourceRect,
    required this.targetCenter,
    required this.onComplete,
  });

  final String imageAsset;
  final Rect sourceRect;
  final Offset targetCenter;
  final VoidCallback onComplete;

  @override
  State<_FlyingProductOverlay> createState() => _FlyingProductOverlayState();
}

class _FlyingProductOverlayState extends State<_FlyingProductOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _flightCurve;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;
  late final Offset _startCenter;
  late final Offset _controlPoint;
  late final double _baseSize;

  @override
  void initState() {
    super.initState();
    _baseSize = math
        .min(widget.sourceRect.width, widget.sourceRect.height)
        .clamp(48.0, 110.0);
    _startCenter = widget.sourceRect.center;

    final dx = widget.targetCenter.dx - _startCenter.dx;
    final dy = widget.targetCenter.dy - _startCenter.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    final arcLift = (distance * 0.32).clamp(72.0, 150.0);

    // Quadratic Bézier control point lifted above the higher of start/end
    // so the product visibly jumps upward before diving into the Cart icon.
    _controlPoint = Offset(
      (_startCenter.dx + widget.targetCenter.dx) / 2,
      math.min(_startCenter.dy, widget.targetCenter.dy) - arcLift,
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    _flightCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.08,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.08,
          end: 0.22,
        ).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 84,
      ),
    ]).animate(_controller);

    _opacityAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.82, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _bezierPoint(double t) {
    final inv = 1.0 - t;
    final x =
        inv * inv * _startCenter.dx +
        2 * inv * t * _controlPoint.dx +
        t * t * widget.targetCenter.dx;
    final y =
        inv * inv * _startCenter.dy +
        2 * inv * t * _controlPoint.dy +
        t * t * widget.targetCenter.dy;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final half = _baseSize / 2;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          child: Container(
            width: _baseSize,
            height: _baseSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.authGreen500.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AppProductImage(
                imagePath: widget.imageAsset,
                width: _baseSize,
                height: _baseSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
          builder: (context, child) {
            final t = _flightCurve.value;
            final pos = _bezierPoint(t);
            final tilt = math.sin(t * math.pi) * 0.14;

            return Stack(
              children: [
                Positioned(
                  left: pos.dx - half,
                  top: pos.dy - half,
                  child: Opacity(
                    opacity: _opacityAnim.value,
                    child: Transform.rotate(
                      angle: tilt,
                      child: Transform.scale(
                        scale: _scaleAnim.value,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
