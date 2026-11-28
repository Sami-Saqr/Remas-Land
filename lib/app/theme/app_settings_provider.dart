import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/storage/prefs_service.dart';

/// Persisted theme mode notifier (light / dark).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final mode = ref.watch(prefsServiceProvider).getThemeMode();
    return mode == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref
        .read(prefsServiceProvider)
        .setThemeMode(mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Persisted locale notifier (en / ar).
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final code = ref.watch(prefsServiceProvider).getLanguageCode();
    return Locale(code == 'ar' ? 'ar' : 'en');
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code == 'ar' ? 'ar' : 'en';
    state = Locale(normalized);
    await ref.read(prefsServiceProvider).setLanguageCode(normalized);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// Persisted user avatar asset override.
class AvatarAssetNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.watch(prefsServiceProvider).getAvatarAsset() ??
        AppAssets.userAvatar;
  }

  Future<void> setAvatarAsset(String asset) async {
    state = asset;
    await ref.read(prefsServiceProvider).setAvatarAsset(asset);
  }
}

final avatarAssetProvider = NotifierProvider<AvatarAssetNotifier, String>(
  AvatarAssetNotifier.new,
);
