import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/domain/product_variant_entity.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

/// BLoC managing product detail loading, selected weight, and quantity count.
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc(this._catalogRepository)
      : super(const ProductDetailState()) {
    on<ProductDetailStarted>(_onStarted);
    on<ProductDetailWeightSelected>(_onWeightSelected);
    on<ProductDetailVariantSelected>(_onVariantSelected);
    on<ProductDetailCountIncremented>(_onCountIncremented);
    on<ProductDetailCountDecremented>(_onCountDecremented);
  }

  final CatalogRepository _catalogRepository;

  Future<void> _onStarted(
    ProductDetailStarted event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(state.copyWith(status: ProductDetailStatus.loading));
    try {
      final product = await _catalogRepository.getProductById(event.productId);
      final variants = product == null
          ? const <ProductVariantEntity>[]
          : await _catalogRepository.getVariantsForProduct(event.productId);
      final defaultIdx = variants.indexWhere((v) => v.isDefault);
      emit(
        state.copyWith(
          status: ProductDetailStatus.loaded,
          product: product,
          variants: variants,
          selectedVariantIndex: defaultIdx >= 0 ? defaultIdx : 0,
          clearProduct: product == null,
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          status: ProductDetailStatus.error,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onWeightSelected(
    ProductDetailWeightSelected event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(state.copyWith(selectedWeightIndex: event.index));
  }

  void _onVariantSelected(
    ProductDetailVariantSelected event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(state.copyWith(selectedVariantIndex: event.index));
  }

  void _onCountIncremented(
    ProductDetailCountIncremented event,
    Emitter<ProductDetailState> emit,
  ) {
    emit(state.copyWith(count: state.count + 1));
  }

  void _onCountDecremented(
    ProductDetailCountDecremented event,
    Emitter<ProductDetailState> emit,
  ) {
    if (state.count > 1) {
      emit(state.copyWith(count: state.count - 1));
    }
  }
}
