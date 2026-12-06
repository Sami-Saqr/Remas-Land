part of 'cart_bloc.dart';

enum CartStatus { initial, loading, loaded, error }

class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.summary,
    this.pairingSuggestions = const [],
    this.availablePromos = const [],
    this.deliveryNote = '',
    this.errorMessage,
  });

  final CartStatus status;
  final CartSummaryEntity? summary;
  final List<ProductEntity> pairingSuggestions;
  final List<PromoCodeEntity> availablePromos;
  final String deliveryNote;
  final String? errorMessage;

  int get distinctItemCount => summary?.distinctItemCount ?? 0;

  CartState copyWith({
    CartStatus? status,
    CartSummaryEntity? summary,
    List<ProductEntity>? pairingSuggestions,
    List<PromoCodeEntity>? availablePromos,
    String? deliveryNote,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      pairingSuggestions: pairingSuggestions ?? this.pairingSuggestions,
      availablePromos: availablePromos ?? this.availablePromos,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        summary,
        pairingSuggestions,
        availablePromos,
        deliveryNote,
        errorMessage,
      ];
}
