import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/domain/home_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

/// BLoC managing the Home storefront feed and Supabase sync refresh.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._homeRepository,
    required this._supabaseProductsService,
    required this._supabaseSyncService,
  }) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<_HomeSupabaseProductsLoaded>(_onSupabaseProductsLoaded);
  }

  final HomeRepository _homeRepository;
  final SupabaseProductsService _supabaseProductsService;
  final SupabaseSyncService _supabaseSyncService;

  Future<void> _onStarted(
    HomeStarted event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading));
    unawaited(_loadSupabaseProducts());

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

  Future<void> _loadSupabaseProducts() async {
    try {
      final products = await _supabaseProductsService.syncProductsToLocalDb();
      if (!isClosed) {
        add(_HomeSupabaseProductsLoaded(products));
      }
    } catch (error, stackTrace) {
      debugPrint('HomeBloc initial Supabase load failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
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
    try {
      await _supabaseSyncService.syncAll();
      final products = await _supabaseProductsService.syncProductsToLocalDb();
      if (!isClosed) {
        emit(state.copyWith(supabaseProducts: products));
      }
    } catch (error, stackTrace) {
      debugPrint('HomeBloc refresh sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      event.completer?.complete();
    }
  }
}
