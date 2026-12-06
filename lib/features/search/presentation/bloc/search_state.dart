part of 'search_bloc.dart';

enum SearchStatus { initial, loading, loaded, error }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.query = const SearchQueryEntity(),
    this.results = const [],
    this.errorMessage,
  });

  final SearchStatus status;
  final SearchQueryEntity query;
  final List<ProductEntity> results;
  final String? errorMessage;

  SearchState copyWith({
    SearchStatus? status,
    SearchQueryEntity? query,
    List<ProductEntity>? results,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, query, results, errorMessage];
}
