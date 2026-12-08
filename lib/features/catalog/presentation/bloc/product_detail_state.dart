part of 'product_detail_bloc.dart';

enum ProductDetailStatus { initial, loading, loaded, error }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.selectedWeightIndex = 1,
    this.count = 1,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final ProductEntity? product;
  final int selectedWeightIndex;
  final int count;
  final String? errorMessage;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    ProductEntity? product,
    bool clearProduct = false,
    int? selectedWeightIndex,
    int? count,
    String? errorMessage,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: clearProduct ? null : (product ?? this.product),
      selectedWeightIndex: selectedWeightIndex ?? this.selectedWeightIndex,
      count: count ?? this.count,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        product,
        selectedWeightIndex,
        count,
        errorMessage,
      ];
}
