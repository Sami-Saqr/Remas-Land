import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';

/// Displays a product, category, or banner image from either a remote HTTP(S)
/// URL (cached via [CachedNetworkImage]) or a bundled local asset path, with
/// themed placeholder and local error fallback states.
class AppProductImage extends StatelessWidget {
  const AppProductImage({
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.fallbackIcon = Icons.local_grocery_store_outlined,
    this.fallbackIconSize = 24,
    this.fallback,
    super.key,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final Widget? fallback;

  bool get _isNetworkUrl =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = colors.accentPrimary;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeW = (width != null && width!.isFinite && width! > 0)
        ? (width! * dpr).round()
        : null;
    final decodeH = (height != null && height!.isFinite && height! > 0)
        ? (height! * dpr).round()
        : null;

    if (imagePath.isEmpty) {
      return _buildFallback(accent, decodeW, decodeH);
    }

    if (_isNetworkUrl) {
      final resolvedAlignment = alignment.resolve(Directionality.of(context));
      return CachedNetworkImage(
        imageUrl: imagePath,
        width: width,
        height: height,
        memCacheWidth: decodeW,
        memCacheHeight: decodeH,
        fit: fit,
        alignment: resolvedAlignment,
        placeholder: (_, _) => ColoredBox(
          color: colors.surfaceTint,
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accent.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
        errorWidget: (_, _, _) => _buildFallback(accent, decodeW, decodeH),
      );
    }

    return Image.asset(
      imagePath,
      width: width,
      height: height,
      cacheWidth: decodeW,
      cacheHeight: decodeH,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => _buildFallback(accent, decodeW, decodeH),
    );
  }

  Widget _buildFallback(Color accent, int? decodeW, int? decodeH) {
    if (fallback != null) return fallback!;
    return Image.asset(
      AppAssets.prodBuffaloMilk,
      width: width,
      height: height,
      cacheWidth: decodeW,
      cacheHeight: decodeH,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => Center(
        child: Icon(
          fallbackIcon,
          size: fallbackIconSize,
          color: accent,
        ),
      ),
    );
  }
}
