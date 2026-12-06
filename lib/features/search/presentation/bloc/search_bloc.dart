import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/domain/search_query_entity.dart';
import 'package:remas_land/features/search/domain/search_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

/// BLoC managing product search query, sale filter, and results.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchStarted>(_onStarted);
    on<SearchKeywordChanged>(_onKeywordChanged);
    on<SearchOnSaleToggled>(_onOnSaleToggled);
    on<SearchCleared>(_onCleared);
  }

  final SearchRepository _repository;

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    await _runSearch(state.query, emit);
  }

  Future<void> _onKeywordChanged(
    SearchKeywordChanged event,
    Emitter<SearchState> emit,
  ) async {
    final nextQuery = state.query.copyWith(keyword: event.keyword.trim());
    await _runSearch(nextQuery, emit);
  }

  Future<void> _onOnSaleToggled(
    SearchOnSaleToggled event,
    Emitter<SearchState> emit,
  ) async {
    final nextQuery = state.query.copyWith(onSaleOnly: event.onSaleOnly);
    await _runSearch(nextQuery, emit);
  }

  Future<void> _onCleared(
    SearchCleared event,
    Emitter<SearchState> emit,
  ) async {
    await _runSearch(const SearchQueryEntity(), emit);
  }

  Future<void> _runSearch(
    SearchQueryEntity query,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(status: SearchStatus.loading, query: query));
    try {
      final results = await _repository.searchProducts(query);
      emit(
        state.copyWith(
          status: SearchStatus.loaded,
          query: query,
          results: results,
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          status: SearchStatus.error,
          query: query,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
