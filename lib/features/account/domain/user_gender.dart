/// User profile gender option.
///
/// [storageValue] preserves the exact `'Male'` / `'Female'` strings persisted
/// in `SharedPreferences`.
enum UserGender {
  male('Male'),
  female('Female');

  const UserGender(this.storageValue);

  /// Serialized value stored in `SharedPreferences`.
  final String storageValue;

  /// Parses a stored gender string, defaulting to [UserGender.male].
  static UserGender fromStorage(String value) {
    return value == female.storageValue ? UserGender.female : UserGender.male;
  }

  /// Localized display label for Arabic or English UI.
  String localizedLabel({required bool isArabic}) {
    if (!isArabic) return storageValue;
    return this == UserGender.male ? 'ذكر' : 'أنثى';
  }
}
