part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed([this.completer]);

  final Completer<void>? completer;

  @override
  List<Object?> get props => [completer];
}

final class _HomeSupabaseProductsLoaded extends HomeEvent {
  const _HomeSupabaseProductsLoaded(this.products);

  final List<ProductEntity> products;

  @override
  List<Object?> get props => [products];
}
