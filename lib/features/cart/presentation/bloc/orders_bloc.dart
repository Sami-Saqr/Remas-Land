import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/cart/domain/cart_repository.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';

part 'orders_event.dart';
part 'orders_state.dart';

/// BLoC managing orders history, filtering, ratings, placing orders, and reordering.
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository) : super(const OrdersState()) {
    on<OrdersStarted>(_onStarted);
    on<OrdersFilterChanged>(_onFilterChanged);
    on<OrderRated>(_onOrderRated);
    on<OrderPlaced>(_onOrderPlaced);
    on<OrderReordered>(_onOrderReordered);
    on<OrdersActionReset>(_onActionReset);
  }

  final OrdersRepository _repository;

  Future<void> _onStarted(
    OrdersStarted event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(status: OrdersStatus.loading));
    await emit.forEach<List<OrderEntity>>(
      _repository.watchOrders(),
      onData: (orders) => state.copyWith(
        status: OrdersStatus.loaded,
        orders: orders,
      ),
      onError: (error, _) => state.copyWith(
        status: OrdersStatus.error,
        errorMessage: error.toString(),
      ),
    );
  }

  void _onFilterChanged(
    OrdersFilterChanged event,
    Emitter<OrdersState> emit,
  ) {
    emit(state.copyWith(selectedFilter: event.filterIndex));
  }

  void _onOrderRated(
    OrderRated event,
    Emitter<OrdersState> emit,
  ) {
    final updated = Map<String, int>.from(state.ratings)
      ..[event.orderId] = event.stars;
    emit(state.copyWith(ratings: updated));
  }

  Future<void> _onOrderPlaced(
    OrderPlaced event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(actionStatus: OrdersActionStatus.submitting));
    try {
      await _repository.placeOrder(
        addressSummary: event.addressSummary,
        paymentMethod: event.paymentMethod,
        payWithWallet: event.payWithWallet,
      );
      emit(
        state.copyWith(
          actionStatus: OrdersActionStatus.placed,
          actionMessage: 'Order placed successfully!',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          actionStatus: OrdersActionStatus.error,
          actionMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onOrderReordered(
    OrderReordered event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(actionStatus: OrdersActionStatus.submitting));
    try {
      await _repository.reorder(event.order);
      emit(
        state.copyWith(
          actionStatus: OrdersActionStatus.reordered,
          actionMessage:
              'Items from ${event.order.orderNumber} added to cart',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          actionStatus: OrdersActionStatus.error,
          actionMessage: error.toString(),
        ),
      );
    }
  }

  void _onActionReset(
    OrdersActionReset event,
    Emitter<OrdersState> emit,
  ) {
    emit(state.copyWith(actionStatus: OrdersActionStatus.idle));
  }
}
