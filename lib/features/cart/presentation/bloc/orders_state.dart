part of 'orders_bloc.dart';

enum OrdersStatus { initial, loading, loaded, error }

enum OrdersActionStatus { idle, submitting, placed, reordered, error }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.selectedFilter = 0,
    this.ratings = const {},
    this.actionStatus = OrdersActionStatus.idle,
    this.actionMessage,
    this.errorMessage,
  });

  final OrdersStatus status;
  final List<OrderEntity> orders;
  final int selectedFilter;
  final Map<String, int> ratings;
  final OrdersActionStatus actionStatus;
  final String? actionMessage;
  final String? errorMessage;

  OrdersState copyWith({
    OrdersStatus? status,
    List<OrderEntity>? orders,
    int? selectedFilter,
    Map<String, int>? ratings,
    OrdersActionStatus? actionStatus,
    String? actionMessage,
    String? errorMessage,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      ratings: ratings ?? this.ratings,
      actionStatus: actionStatus ?? this.actionStatus,
      actionMessage: actionMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        orders,
        selectedFilter,
        ratings,
        actionStatus,
        actionMessage,
        errorMessage,
      ];
}
