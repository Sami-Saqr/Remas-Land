/// Lifecycle states of a customer order.
///
/// [storageValue] preserves the exact string persisted in SQLite (`orders.status`).
enum OrderStatus {
  preparing('preparing'),
  onTheWay('on_the_way'),
  delivered('delivered'),
  cancelled('cancelled');

  const OrderStatus(this.storageValue);

  /// Serialized database value for `orders.status`.
  final String storageValue;

  /// Storage values representing orders currently in flight.
  static const List<String> activeStorageValues = ['preparing', 'on_the_way'];

  /// Parses a stored status string, defaulting unknown values to [onTheWay].
  static OrderStatus fromStorage(String value) {
    return switch (value) {
      'preparing' => OrderStatus.preparing,
      'on_the_way' => OrderStatus.onTheWay,
      'delivered' => OrderStatus.delivered,
      'cancelled' => OrderStatus.cancelled,
      _ => OrderStatus.onTheWay,
    };
  }

  /// Whether this order is still being prepared or delivered.
  bool get isActive =>
      this == OrderStatus.preparing || this == OrderStatus.onTheWay;

  /// Zero-based step index for the 4-stage delivery tracking timeline.
  int get trackingStepIndex {
    return switch (this) {
      OrderStatus.delivered => 3,
      OrderStatus.onTheWay => 2,
      OrderStatus.preparing => 1,
      OrderStatus.cancelled => 2,
    };
  }
}
