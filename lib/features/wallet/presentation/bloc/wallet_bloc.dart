import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/wallet/domain/wallet_entity.dart';
import 'package:remas_land/features/wallet/domain/wallet_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

/// BLoC watching wallet balance, transactions, and saved cards.
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc(this._repository)
      : super(WalletState(isBalanceHidden: _repository.isBalanceHidden())) {
    on<WalletStarted>(_onStarted);
    on<WalletBalanceVisibilityToggled>(_onBalanceVisibilityToggled);
    on<_WalletAccountLoaded>(_onAccountLoaded);
    on<_WalletTransactionsLoaded>(_onTransactionsLoaded);
    on<_WalletSavedCardsLoaded>(_onSavedCardsLoaded);
    on<_WalletErrorOccurred>(_onErrorOccurred);
  }

  final WalletRepository _repository;
  StreamSubscription<WalletEntity>? _walletSub;
  StreamSubscription<List<WalletTransactionEntity>>? _txSub;
  StreamSubscription<List<SavedCardEntity>>? _cardsSub;

  Future<void> _onStarted(
    WalletStarted event,
    Emitter<WalletState> emit,
  ) async {
    emit(state.copyWith(status: WalletStatus.loading));
    await _cancelSubscriptions();

    _walletSub = _repository.watchWallet().listen(
      (wallet) => add(_WalletAccountLoaded(wallet)),
      onError: (Object error) => add(_WalletErrorOccurred(error.toString())),
    );
    _txSub = _repository.watchTransactions().listen(
      (txs) => add(_WalletTransactionsLoaded(txs)),
      onError: (Object error) => add(_WalletErrorOccurred(error.toString())),
    );
    _cardsSub = _repository.watchSavedCards().listen(
      (cards) => add(_WalletSavedCardsLoaded(cards)),
      onError: (Object error) => add(_WalletErrorOccurred(error.toString())),
    );
  }

  Future<void> _onBalanceVisibilityToggled(
    WalletBalanceVisibilityToggled event,
    Emitter<WalletState> emit,
  ) async {
    final next = !state.isBalanceHidden;
    emit(state.copyWith(isBalanceHidden: next));
    await _repository.setBalanceHidden(next);
  }

  void _onAccountLoaded(
    _WalletAccountLoaded event,
    Emitter<WalletState> emit,
  ) {
    emit(
      state.copyWith(
        status: WalletStatus.loaded,
        wallet: event.wallet,
      ),
    );
  }

  void _onTransactionsLoaded(
    _WalletTransactionsLoaded event,
    Emitter<WalletState> emit,
  ) {
    emit(
      state.copyWith(
        status: WalletStatus.loaded,
        transactions: event.transactions,
      ),
    );
  }

  void _onSavedCardsLoaded(
    _WalletSavedCardsLoaded event,
    Emitter<WalletState> emit,
  ) {
    emit(
      state.copyWith(
        status: WalletStatus.loaded,
        savedCards: event.cards,
      ),
    );
  }

  void _onErrorOccurred(
    _WalletErrorOccurred event,
    Emitter<WalletState> emit,
  ) {
    emit(
      state.copyWith(
        status: WalletStatus.error,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _cancelSubscriptions() async {
    await _walletSub?.cancel();
    await _txSub?.cancel();
    await _cardsSub?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelSubscriptions();
    return super.close();
  }
}
