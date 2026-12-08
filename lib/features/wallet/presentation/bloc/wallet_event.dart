part of 'wallet_bloc.dart';

sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => [];
}

final class WalletStarted extends WalletEvent {
  const WalletStarted();
}

final class WalletBalanceVisibilityToggled extends WalletEvent {
  const WalletBalanceVisibilityToggled();
}

final class _WalletAccountLoaded extends WalletEvent {
  const _WalletAccountLoaded(this.wallet);

  final WalletEntity wallet;

  @override
  List<Object?> get props => [wallet];
}

final class _WalletTransactionsLoaded extends WalletEvent {
  const _WalletTransactionsLoaded(this.transactions);

  final List<WalletTransactionEntity> transactions;

  @override
  List<Object?> get props => [transactions];
}

final class _WalletSavedCardsLoaded extends WalletEvent {
  const _WalletSavedCardsLoaded(this.cards);

  final List<SavedCardEntity> cards;

  @override
  List<Object?> get props => [cards];
}

final class _WalletErrorOccurred extends WalletEvent {
  const _WalletErrorOccurred(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
