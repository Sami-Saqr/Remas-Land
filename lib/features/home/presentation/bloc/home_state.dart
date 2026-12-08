part of 'home_bloc.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.feed,
    this.supabaseProducts = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final HomeFeedEntity? feed;
  final List<ProductEntity> supabaseProducts;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    HomeFeedEntity? feed,
    List<ProductEntity>? supabaseProducts,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      feed: feed ?? this.feed,
      supabaseProducts: supabaseProducts ?? this.supabaseProducts,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, feed, supabaseProducts, errorMessage];
}
