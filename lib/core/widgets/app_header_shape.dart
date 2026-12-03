import 'package:flutter/material.dart';

/// Builds a smooth, C1-continuous organic wave path along the bottom edge of
/// [rect], strictly bounded within `[rect.bottom - waveHeight, rect.bottom]`.
Path buildHeaderWavePath(Rect rect, {double waveHeight = 16}) {
  final w = rect.width;
  final h = waveHeight.clamp(0.0, rect.height);
  final left = rect.left;
  final top = rect.top;
  final right = rect.right;
  final bottom = rect.bottom;

  if (h <= 0 || w <= 0) {
    return Path()..addRect(rect);
  }

  return Path()
    ..moveTo(left, top)
    ..lineTo(left, bottom - h * 0.35)
    // Segment 1: left edge -> smooth crest at 25% width (horizontal tangent).
    ..cubicTo(
      left + w * 0.08,
      bottom - h * 0.15,
      left + w * 0.15,
      bottom,
      left + w * 0.25,
      bottom,
    )
    // Segment 2: crest at 25% -> graceful trough at 68% width (horizontal tangents).
    ..cubicTo(
      left + w * 0.42,
      bottom,
      left + w * 0.52,
      bottom - h,
      left + w * 0.68,
      bottom - h,
    )
    // Segment 3: trough at 68% -> soft downward finish at right edge.
    ..cubicTo(
      left + w * 0.82,
      bottom - h,
      left + w * 0.90,
      bottom - h * 0.22,
      right,
      bottom - h * 0.22,
    )
    ..lineTo(right, top)
    ..close();
}

/// A [ShapeBorder] that sculpts the bottom edge of an [AppBar] or [Material]
/// header into Remas Land's signature smooth wave silhouette.
class AppHeaderWaveBorder extends ShapeBorder {
  const AppHeaderWaveBorder({this.waveHeight = 16});

  /// Vertical depth of the bottom wave curve.
  final double waveHeight;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      buildHeaderWavePath(rect, waveHeight: waveHeight);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) =>
      AppHeaderWaveBorder(waveHeight: waveHeight * t);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppHeaderWaveBorder && other.waveHeight == waveHeight;

  @override
  int get hashCode => waveHeight.hashCode;
}

/// A [CustomClipper] matching [AppHeaderWaveBorder] for custom header containers.
class AppHeaderWaveClipper extends CustomClipper<Path> {
  const AppHeaderWaveClipper({this.waveHeight = 14});

  /// Vertical depth of the bottom wave curve.
  final double waveHeight;

  @override
  Path getClip(Size size) =>
      buildHeaderWavePath(Offset.zero & size, waveHeight: waveHeight);

  @override
  bool shouldReclip(AppHeaderWaveClipper oldClipper) =>
      oldClipper.waveHeight != waveHeight;
}
