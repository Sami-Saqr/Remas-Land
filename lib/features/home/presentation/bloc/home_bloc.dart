import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/domain/home_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

/// BLoC managing the Home storefront feed (offline SQLite mode).
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._homeRepository,
    SupabaseSyncService? supabaseSyncService,
    SupabaseProductsService? supabaseProductsService,
  }) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<_HomeSupabaseProductsLoaded>(_onSupabaseProductsLoaded);
  }

  final HomeRepository _homeRepository;

  Future<void> _onStarted(
    HomeStarted event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading));

    await emit.forEach<HomeFeedEntity>(
      _homeRepository.watchHomeFeed(),
      onData: (feed) => state.copyWith(
        status: HomeStatus.loaded,
        feed: feed,
      ),
      onError: (error, _) => state.copyWith(
        status: HomeStatus.error,
        errorMessage: error.toString(),
      ),
    );
  }

  void _onSupabaseProductsLoaded(
    _HomeSupabaseProductsLoaded event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(supabaseProducts: event.products));
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    event.completer?.complete();
  }
}
