/// Strategy interface for computing a promo discount in integer piasters.
///
/// Adding a new promo discount formula (e.g. tiered or free-shipping) requires
/// adding a new [DiscountStrategy] implementation without editing cart math.
abstract interface class DiscountStrategy {
  /// Computes the discount in integer piasters for [subtotalPiasters],
  /// clamped to `[0, subtotalPiasters]`.
  int calculateDiscountPiasters({
    required int subtotalPiasters,
    required int discountValue,
  });
}

/// Applies a percentage discount (`discountValue` = 0..100).
final class PercentageDiscountStrategy implements DiscountStrategy {
  const PercentageDiscountStrategy();

  @override
  int calculateDiscountPiasters({
    required int subtotalPiasters,
    required int discountValue,
  }) {
    if (subtotalPiasters <= 0 || discountValue <= 0) return 0;
    final raw = (subtotalPiasters * discountValue) ~/ 100;
    return raw > subtotalPiasters ? subtotalPiasters : raw;
  }
}

/// Applies a fixed discount amount (`discountValue` in integer piasters).
final class FixedAmountDiscountStrategy implements DiscountStrategy {
  const FixedAmountDiscountStrategy();

  @override
  int calculateDiscountPiasters({
    required int subtotalPiasters,
    required int discountValue,
  }) {
    if (subtotalPiasters <= 0 || discountValue <= 0) return 0;
    return discountValue > subtotalPiasters ? subtotalPiasters : discountValue;
  }
}

/// Supported promo code discount types mapped to their [DiscountStrategy].
///
/// [storageValue] preserves the exact `'percent'` / `'fixed'` values stored in
/// SQLite (`promo_codes.discount_type`) and Supabase.
enum PromoDiscountType {
  percent('percent', PercentageDiscountStrategy()),
  fixed('fixed', FixedAmountDiscountStrategy());

  const PromoDiscountType(this.storageValue, this.strategy);

  /// Serialized database/API value.
  final String storageValue;

  /// Calculation strategy for this discount type.
  final DiscountStrategy strategy;

  /// Parses a stored discount type string, defaulting to [PromoDiscountType.fixed].
  static PromoDiscountType fromStorage(String value) {
    return value == percent.storageValue
        ? PromoDiscountType.percent
        : PromoDiscountType.fixed;
  }
}
