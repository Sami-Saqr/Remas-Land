import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/storage/prefs_service.dart';

/// Immutable UI settings state (theme mode, locale, user avatar asset).
class AppSettingsState extends Equatable {
  const AppSettingsState({
    required this.themeMode,
    required this.locale,
    required this.avatarAsset,
  });

  factory AppSettingsState.fromPrefs(PrefsService prefs) {
    final mode = prefs.getThemeMode();
    final code = prefs.getLanguageCode();
    var avatar = prefs.getAvatarAsset() ?? AppAssets.userAvatar;
    if (avatar.startsWith('assets/images/') && avatar.endsWith('.png')) {
      avatar = '${avatar.substring(0, avatar.length - 4)}.webp';
    }
    return AppSettingsState(
      themeMode: mode == 'dark' ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(code == 'en' ? 'en' : 'ar'),
      avatarAsset: avatar,
    );
  }

  final ThemeMode themeMode;
  final Locale locale;
  final String avatarAsset;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? avatarAsset,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale, avatarAsset];
}

/// Persisted theme, locale, and avatar Cubit backed by [PrefsService].
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._prefs) : super(AppSettingsState.fromPrefs(_prefs));

  final PrefsService _prefs;

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setThemeMode(mode == ThemeMode.dark ? 'dark' : 'light');
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code == 'en' ? 'en' : 'ar';
    emit(state.copyWith(locale: Locale(normalized)));
    await _prefs.setLanguageCode(normalized);
  }

  Future<void> setAvatarAsset(String asset) async {
    emit(state.copyWith(avatarAsset: asset));
    await _prefs.setAvatarAsset(asset);
  }
}
