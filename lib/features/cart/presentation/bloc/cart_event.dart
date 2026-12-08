part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

final class CartStarted extends CartEvent {
  const CartStarted();
}

final class CartItemAdded extends CartEvent {
  const CartItemAdded(this.productId, {this.quantity = 1});

  final String productId;
  final int quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

final class CartItemQuantityUpdated extends CartEvent {
  const CartItemQuantityUpdated(this.productId, this.quantity);

  final String productId;
  final int quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class CartPromoApplied extends CartEvent {
  const CartPromoApplied(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class CartDeliveryNoteChanged extends CartEvent {
  const CartDeliveryNoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class CartDeliveryNoteCleared extends CartEvent {
  const CartDeliveryNoteCleared();
}

final class _CartSummaryUpdated extends CartEvent {
  const _CartSummaryUpdated(this.summary);

  final CartSummaryEntity summary;

  @override
  List<Object?> get props => [summary];
}

final class _CartPairingsUpdated extends CartEvent {
  const _CartPairingsUpdated(this.pairings);

  final List<ProductEntity> pairings;

  @override
  List<Object?> get props => [pairings];
}

final class _CartPromosUpdated extends CartEvent {
  const _CartPromosUpdated(this.promos);

  final List<PromoCodeEntity> promos;

  @override
  List<Object?> get props => [promos];
}

final class _CartErrorOccurred extends CartEvent {
  const _CartErrorOccurred(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
