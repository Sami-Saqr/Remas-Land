part of 'orders_bloc.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

final class OrdersStarted extends OrdersEvent {
  const OrdersStarted();
}

final class OrdersFilterChanged extends OrdersEvent {
  const OrdersFilterChanged(this.filterIndex);

  final int filterIndex;

  @override
  List<Object?> get props => [filterIndex];
}

final class OrderRated extends OrdersEvent {
  const OrderRated(this.orderId, this.stars);

  final String orderId;
  final int stars;

  @override
  List<Object?> get props => [orderId, stars];
}

final class OrderPlaced extends OrdersEvent {
  const OrderPlaced({
    required this.addressSummary,
    required this.paymentMethod,
    required this.payWithWallet,
  });

  final String addressSummary;
  final String paymentMethod;
  final bool payWithWallet;

  @override
  List<Object?> get props => [addressSummary, paymentMethod, payWithWallet];
}

final class OrderReordered extends OrdersEvent {
  const OrderReordered(this.order);

  final OrderEntity order;

  @override
  List<Object?> get props => [order];
}

final class OrdersActionReset extends OrdersEvent {
  const OrdersActionReset();
}
