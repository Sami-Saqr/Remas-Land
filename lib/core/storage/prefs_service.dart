import 'package:remas_land/core/errors/failures.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight preferences wrapper backed by [SharedPreferences].
class PrefsService {
  const PrefsService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keySeedVersion = 'seed_version';
  static const String _keySeedContentSignature = 'seed_content_signature';
  static const String _keyBalanceHidden = 'wallet_balance_hidden';
  static const String _keyActivePromoCode = 'cart_active_promo_code';
  static const String _keyColdPackagingAlert = 'pref_cold_packaging_alert';
  static const String _keyDietaryLactoseFree = 'pref_dietary_lactose_free';
  static const String _keyThemeMode = 'pref_theme_mode';
  static const String _keyLanguageCode = 'pref_language_code';
  static const String _keyAvatarAsset = 'pref_avatar_asset';
  static const String _keyIsLoggedIn = 'pref_is_logged_in';
  static const String _keyHasSeenOnboarding = 'pref_has_seen_onboarding';
  static const String _keyReadNotificationIds = 'pref_read_notification_ids';
  static const String _keyProfileEmail = 'pref_profile_email';
  static const String _keyProfileGender = 'pref_profile_gender';
  static const String _keyProfileDob = 'pref_profile_dob';
  static const String _keyAccountType = 'pref_account_type';
  static const String _keyMarketBusinessType = 'pref_market_business_type';

  int getSeedVersion() => _prefs.getInt(_keySeedVersion) ?? 0;

  Future<void> setSeedVersion(int version) async {
    try {
      await _prefs.setInt(_keySeedVersion, version);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save seed version: $error');
    }
  }

  String? getSeedContentSignature() =>
      _prefs.getString(_keySeedContentSignature);

  Future<void> setSeedContentSignature(String signature) async {
    try {
      await _prefs.setString(_keySeedContentSignature, signature);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save seed content signature: $error');
    }
  }

  bool isBalanceHidden() => _prefs.getBool(_keyBalanceHidden) ?? false;

  Future<void> setBalanceHidden(bool hidden) async {
    try {
      await _prefs.setBool(_keyBalanceHidden, hidden);
    } on Exception catch (error) {
      throw StorageFailure('Unable to update balance visibility: $error');
    }
  }

  String? getActivePromoCode() => _prefs.getString(_keyActivePromoCode);

  Future<void> setActivePromoCode(String? code) async {
    try {
      if (code == null || code.isEmpty) {
        await _prefs.remove(_keyActivePromoCode);
      } else {
        await _prefs.setString(_keyActivePromoCode, code);
      }
    } on Exception catch (error) {
      throw StorageFailure('Unable to save promo code: $error');
    }
  }

  bool getColdPackagingAlert() =>
      _prefs.getBool(_keyColdPackagingAlert) ?? true;

  Future<void> setColdPackagingAlert(bool enabled) async {
    try {
      await _prefs.setBool(_keyColdPackagingAlert, enabled);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save packaging alert setting: $error');
    }
  }

  bool getDietaryLactoseFree() =>
      _prefs.getBool(_keyDietaryLactoseFree) ?? false;

  Future<void> setDietaryLactoseFree(bool enabled) async {
    try {
      await _prefs.setBool(_keyDietaryLactoseFree, enabled);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save dietary preference: $error');
    }
  }

  String getThemeMode() => _prefs.getString(_keyThemeMode) ?? 'light';

  Future<void> setThemeMode(String mode) async {
    try {
      await _prefs.setString(_keyThemeMode, mode);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save theme mode: $error');
    }
  }

  String getLanguageCode() => _prefs.getString(_keyLanguageCode) ?? 'ar';

  Future<void> setLanguageCode(String code) async {
    try {
      await _prefs.setString(_keyLanguageCode, code);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save language preference: $error');
    }
  }

  String? getAvatarAsset() => _prefs.getString(_keyAvatarAsset);

  Future<void> setAvatarAsset(String asset) async {
    try {
      await _prefs.setString(_keyAvatarAsset, asset);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save avatar asset: $error');
    }
  }

  bool isLoggedIn() => _prefs.getBool(_keyIsLoggedIn) ?? false;

  Future<void> setLoggedIn(bool loggedIn) async {
    try {
      await _prefs.setBool(_keyIsLoggedIn, loggedIn);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save login state: $error');
    }
  }

  bool hasSeenOnboarding() => _prefs.getBool(_keyHasSeenOnboarding) ?? false;

  Future<void> setHasSeenOnboarding(bool seen) async {
    try {
      await _prefs.setBool(_keyHasSeenOnboarding, seen);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save onboarding state: $error');
    }
  }

  Set<String> getReadNotificationIds() {
    return (_prefs.getStringList(_keyReadNotificationIds) ?? const []).toSet();
  }

  Future<void> setReadNotificationIds(Set<String> ids) async {
    try {
      await _prefs.setStringList(_keyReadNotificationIds, ids.toList());
    } on Exception catch (error) {
      throw StorageFailure('Unable to save read notifications: $error');
    }
  }

  String getProfileEmail() => _prefs.getString(_keyProfileEmail) ?? '';

  Future<void> setProfileEmail(String email) async {
    try {
      await _prefs.setString(_keyProfileEmail, email);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save profile email: $error');
    }
  }

  String getProfileGender() => _prefs.getString(_keyProfileGender) ?? 'Male';

  Future<void> setProfileGender(String gender) async {
    try {
      await _prefs.setString(_keyProfileGender, gender);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save profile gender: $error');
    }
  }

  String getProfileDob() => _prefs.getString(_keyProfileDob) ?? '';

  Future<void> setProfileDob(String dob) async {
    try {
      await _prefs.setString(_keyProfileDob, dob);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save profile date of birth: $error');
    }
  }

  String getAccountType() => _prefs.getString(_keyAccountType) ?? 'customer';

  Future<void> setAccountType(String type) async {
    try {
      await _prefs.setString(_keyAccountType, type);
    } on Exception catch (error) {
      throw StorageFailure('Unable to save account type: $error');
    }
  }

  String? getMarketBusinessType() => _prefs.getString(_keyMarketBusinessType);

  Future<void> setMarketBusinessType(String? businessType) async {
    try {
      if (businessType == null || businessType.isEmpty) {
        await _prefs.remove(_keyMarketBusinessType);
      } else {
        await _prefs.setString(_keyMarketBusinessType, businessType);
      }
    } on Exception catch (error) {
      throw StorageFailure('Unable to save market business type: $error');
    }
  }
}
