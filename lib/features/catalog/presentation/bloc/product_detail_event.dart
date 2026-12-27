part of 'product_detail_bloc.dart';

sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

final class ProductDetailStarted extends ProductDetailEvent {
  const ProductDetailStarted(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class ProductDetailWeightSelected extends ProductDetailEvent {
  const ProductDetailWeightSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class ProductDetailVariantSelected extends ProductDetailEvent {
  const ProductDetailVariantSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class ProductDetailCountIncremented extends ProductDetailEvent {
  const ProductDetailCountIncremented();
}

final class ProductDetailCountDecremented extends ProductDetailEvent {
  const ProductDetailCountDecremented();
}
