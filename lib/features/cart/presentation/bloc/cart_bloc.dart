import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/domain/cart_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

part 'cart_event.dart';
part 'cart_state.dart';

/// App-wide BLoC managing cart summary, pairing suggestions, promos, and delivery note.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemQuantityUpdated>(_onItemQuantityUpdated);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartPromoApplied>(_onPromoApplied);
    on<CartDeliveryNoteChanged>(_onDeliveryNoteChanged);
    on<CartDeliveryNoteCleared>(_onDeliveryNoteCleared);
    on<_CartSummaryUpdated>(_onSummaryUpdated);
    on<_CartPairingsUpdated>(_onPairingsUpdated);
    on<_CartPromosUpdated>(_onPromosUpdated);
    on<_CartErrorOccurred>(_onErrorOccurred);
  }

  final CartRepository _repository;
  StreamSubscription<CartSummaryEntity>? _summarySub;
  StreamSubscription<List<ProductEntity>>? _pairingsSub;
  StreamSubscription<List<PromoCodeEntity>>? _promosSub;

  Future<void> _onStarted(
    CartStarted event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.loading));
    await _cancelSubscriptions();

    _summarySub = _repository.watchCartSummary().listen(
      (summary) => add(_CartSummaryUpdated(summary)),
      onError: (Object error) => add(_CartErrorOccurred(error.toString())),
    );
    _pairingsSub = _repository.watchPairingSuggestions().listen(
      (pairings) => add(_CartPairingsUpdated(pairings)),
      onError: (Object error) => add(_CartErrorOccurred(error.toString())),
    );
    _promosSub = _repository.watchAvailablePromos().listen(
      (promos) => add(_CartPromosUpdated(promos)),
      onError: (Object error) => add(_CartErrorOccurred(error.toString())),
    );
  }

  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    await _repository.addOrIncrement(event.productId, delta: event.quantity);
  }

  Future<void> _onItemQuantityUpdated(
    CartItemQuantityUpdated event,
    Emitter<CartState> emit,
  ) async {
    await _repository.setQuantity(event.productId, event.quantity);
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    await _repository.removeItem(event.productId);
  }

  Future<void> _onPromoApplied(
    CartPromoApplied event,
    Emitter<CartState> emit,
  ) async {
    await _repository.applyPromoCode(event.code);
  }

  void _onDeliveryNoteChanged(
    CartDeliveryNoteChanged event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(deliveryNote: event.note));
  }

  void _onDeliveryNoteCleared(
    CartDeliveryNoteCleared event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(deliveryNote: ''));
  }

  void _onSummaryUpdated(
    _CartSummaryUpdated event,
    Emitter<CartState> emit,
  ) {
    emit(
      state.copyWith(
        status: CartStatus.loaded,
        summary: event.summary,
      ),
    );
  }

  void _onPairingsUpdated(
    _CartPairingsUpdated event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(pairingSuggestions: event.pairings));
  }

  void _onPromosUpdated(
    _CartPromosUpdated event,
    Emitter<CartState> emit,
  ) {
    emit(state.copyWith(availablePromos: event.promos));
  }

  void _onErrorOccurred(
    _CartErrorOccurred event,
    Emitter<CartState> emit,
  ) {
    emit(
      state.copyWith(
        status: CartStatus.error,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _cancelSubscriptions() async {
    await _summarySub?.cancel();
    await _pairingsSub?.cancel();
    await _promosSub?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelSubscriptions();
    return super.close();
  }
}
