import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Displays a product image from either a remote HTTP(S) URL (e.g. Supabase)
/// or a bundled local asset path, with clean loading and fallback states.
class AppProductImage extends StatelessWidget {
  const AppProductImage({
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallbackIcon = Icons.local_grocery_store_outlined,
    this.fallbackIconSize = 24,
    super.key,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double fallbackIconSize;

  bool get _isNetworkUrl =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accentPrimary;

    if (imagePath.isEmpty) {
      return _buildFallback(accent);
    }

    if (_isNetworkUrl) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accent.withValues(alpha: 0.5),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _buildFallback(accent),
      );
    }

    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _buildFallback(accent),
    );
  }

  Widget _buildFallback(Color accent) {
    return Center(
      child: Icon(
        fallbackIcon,
        size: fallbackIconSize,
        color: accent,
      ),
    );
  }
}
