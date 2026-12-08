part of 'wallet_bloc.dart';

enum WalletStatus { initial, loading, loaded, error }

class WalletState extends Equatable {
  const WalletState({
    this.status = WalletStatus.initial,
    this.wallet,
    this.transactions = const [],
    this.savedCards = const [],
    this.isBalanceHidden = false,
    this.errorMessage,
  });

  final WalletStatus status;
  final WalletEntity? wallet;
  final List<WalletTransactionEntity> transactions;
  final List<SavedCardEntity> savedCards;
  final bool isBalanceHidden;
  final String? errorMessage;

  WalletState copyWith({
    WalletStatus? status,
    WalletEntity? wallet,
    List<WalletTransactionEntity>? transactions,
    List<SavedCardEntity>? savedCards,
    bool? isBalanceHidden,
    String? errorMessage,
  }) {
    return WalletState(
      status: status ?? this.status,
      wallet: wallet ?? this.wallet,
      transactions: transactions ?? this.transactions,
      savedCards: savedCards ?? this.savedCards,
      isBalanceHidden: isBalanceHidden ?? this.isBalanceHidden,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        wallet,
        transactions,
        savedCards,
        isBalanceHidden,
        errorMessage,
      ];
}
