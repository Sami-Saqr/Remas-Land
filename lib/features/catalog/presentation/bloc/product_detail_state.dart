part of 'product_detail_bloc.dart';

enum ProductDetailStatus { initial, loading, loaded, error }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.variants = const [],
    this.selectedVariantIndex = 0,
    this.selectedWeightIndex = 1,
    this.count = 1,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final ProductEntity? product;
  final List<ProductVariantEntity> variants;
  final int selectedVariantIndex;
  final int selectedWeightIndex;
  final int count;
  final String? errorMessage;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    ProductEntity? product,
    List<ProductVariantEntity>? variants,
    int? selectedVariantIndex,
    bool clearProduct = false,
    int? selectedWeightIndex,
    int? count,
    String? errorMessage,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: clearProduct ? null : (product ?? this.product),
      variants: variants ?? this.variants,
      selectedVariantIndex: selectedVariantIndex ?? this.selectedVariantIndex,
      selectedWeightIndex: selectedWeightIndex ?? this.selectedWeightIndex,
      count: count ?? this.count,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        product,
        variants,
        selectedVariantIndex,
        selectedWeightIndex,
        count,
        errorMessage,
      ];
}
