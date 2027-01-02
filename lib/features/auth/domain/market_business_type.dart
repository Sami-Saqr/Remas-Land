/// Business sub-type selected by Market accounts during registration
/// (Figma nodes 450:4335 EN / 505:63227 AR).
enum MarketBusinessType {
  wholesale('wholesale'),
  largeColdStore('large_cold_store'),
  mall('mall'),
  retailChain('retail_chain'),
  supermarket('supermarket'),
  dairyShop('dairy_shop');

  const MarketBusinessType(this.storageValue);

  /// Stable serialized value persisted in `SharedPreferences`.
  final String storageValue;

  /// Parses a stored business type string, or returns `null` if unset/unknown.
  static MarketBusinessType? fromStorage(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final type in MarketBusinessType.values) {
      if (type.storageValue == value) return type;
    }
    return null;
  }

  /// Localized card title matching the Figma EN and AR screens.
  String localizedTitle({required bool isArabic}) {
    return switch (this) {
      MarketBusinessType.wholesale => isArabic ? 'تاجر جملة' : 'Wholesale',
      MarketBusinessType.largeColdStore =>
        isArabic ? 'مخزن تبريد كبير' : 'Large Cold Store',
      MarketBusinessType.mall => isArabic ? 'مركز تجاري' : 'Mall',
      MarketBusinessType.retailChain =>
        isArabic ? 'سلسلة متاجر تجزئة' : 'Retail Chain',
      MarketBusinessType.supermarket => isArabic ? 'سوبر ماركت' : 'Supermarket',
      MarketBusinessType.dairyShop => isArabic ? 'متجر ألبان' : 'Dairy Shop',
    };
  }

  /// Localized card description matching the Figma EN and AR screens.
  String localizedSubtitle({required bool isArabic}) {
    return switch (this) {
      MarketBusinessType.wholesale =>
        isArabic
            ? 'يشتري بالجملة ويبيع لتجّار التجزئة'
            : 'Buys in Bulk and resells to retailers',
      MarketBusinessType.largeColdStore =>
        isArabic
            ? 'مخزن مبرد يورّد للسوبر ماركت'
            : 'Refrigerated storage that supplies supermarket',
      MarketBusinessType.mall =>
        isArabic
            ? 'مركز تجاري يشتري نيابةً عن متاجره'
            : 'A shopping mall buying on behalf of its stores.',
      MarketBusinessType.retailChain =>
        isArabic
            ? 'مركز تجاري يشتري نيابةً عن متاجره'
            : 'A shopping mall buying on behalf of its stores.',
      MarketBusinessType.supermarket =>
        isArabic ? 'يبيع مباشرةً للمستهلكين' : 'Sells directly to consumers',
      MarketBusinessType.dairyShop =>
        isArabic
            ? 'مركز تجاري يشتري نيابةً عن متاجره'
            : 'A shopping mall buying on behalf of its stores.',
    };
  }
}
