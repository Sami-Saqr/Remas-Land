import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:remas_land/core/constants/app_assets.dart';

/// Resolves a stored avatar path (either an `assets/...` bundle path or a
/// persisted local file path from the camera/gallery) into an [ImageProvider].
ImageProvider<Object> appAvatarImageProvider(
  String avatarPath, {
  String fallbackAsset = AppAssets.userAvatar,
}) {
  if (avatarPath.isEmpty) {
    return AssetImage(fallbackAsset);
  }
  if (avatarPath.startsWith('assets/')) {
    return AssetImage(avatarPath);
  }
  if (!kIsWeb) {
    final file = File(avatarPath);
    if (file.existsSync()) {
      return FileImage(file);
    }
  }
  return AssetImage(fallbackAsset);
}
