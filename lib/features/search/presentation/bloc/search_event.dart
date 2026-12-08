part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

final class SearchStarted extends SearchEvent {
  const SearchStarted();
}

final class SearchKeywordChanged extends SearchEvent {
  const SearchKeywordChanged(this.keyword);

  final String keyword;

  @override
  List<Object?> get props => [keyword];
}

final class SearchOnSaleToggled extends SearchEvent {
  const SearchOnSaleToggled(this.onSaleOnly);

  final bool onSaleOnly;

  @override
  List<Object?> get props => [onSaleOnly];
}

final class SearchCleared extends SearchEvent {
  const SearchCleared();
}
