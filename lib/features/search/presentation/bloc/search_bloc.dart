import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/domain/search_query_entity.dart';
import 'package:remas_land/features/search/domain/search_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

/// BLoC managing product search query, sale filter, and results with a 300ms
/// debounce and sequence guard to drop stale in-flight queries.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchStarted>(_onStarted);
    on<SearchKeywordChanged>(_onKeywordChanged);
    on<_SearchDebouncedRequested>(_onDebouncedRequested);
    on<SearchOnSaleToggled>(_onOnSaleToggled);
    on<SearchCleared>(_onCleared);
  }

  static const Duration _debounceDuration = Duration(milliseconds: 300);

  final SearchRepository _repository;
  Timer? _debounceTimer;
  int _requestSequence = 0;

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    await _runSearch(state.query, emit);
  }

  void _onKeywordChanged(
    SearchKeywordChanged event,
    Emitter<SearchState> emit,
  ) {
    final nextQuery = state.query.copyWith(keyword: event.keyword.trim());
    _debounceTimer?.cancel();
    if (nextQuery.keyword.isEmpty) {
      add(_SearchDebouncedRequested(nextQuery));
      return;
    }
    emit(state.copyWith(query: nextQuery));
    _debounceTimer = Timer(_debounceDuration, () {
      if (!isClosed) {
        add(_SearchDebouncedRequested(nextQuery));
      }
    });
  }

  Future<void> _onDebouncedRequested(
    _SearchDebouncedRequested event,
    Emitter<SearchState> emit,
  ) async {
    await _runSearch(event.query, emit);
  }

  Future<void> _onOnSaleToggled(
    SearchOnSaleToggled event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    final nextQuery = state.query.copyWith(onSaleOnly: event.onSaleOnly);
    await _runSearch(nextQuery, emit);
  }

  Future<void> _onCleared(
    SearchCleared event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    await _runSearch(const SearchQueryEntity(), emit);
  }

  Future<void> _runSearch(
    SearchQueryEntity query,
    Emitter<SearchState> emit,
  ) async {
    final reqId = ++_requestSequence;
    emit(state.copyWith(status: SearchStatus.loading, query: query));
    try {
      final results = await _repository.searchProducts(query);
      if (reqId != _requestSequence) return;
      emit(
        state.copyWith(
          status: SearchStatus.loaded,
          query: query,
          results: results,
        ),
      );
    } on Exception catch (error) {
      if (reqId != _requestSequence) return;
      emit(
        state.copyWith(
          status: SearchStatus.error,
          query: query,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}

final class _SearchDebouncedRequested extends SearchEvent {
  const _SearchDebouncedRequested(this.query);

  final SearchQueryEntity query;

  @override
  List<Object?> get props => [query];
}
