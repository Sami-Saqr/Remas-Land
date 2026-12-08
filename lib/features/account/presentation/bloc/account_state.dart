part of 'account_bloc.dart';

enum AccountStatus { initial, loading, loaded, error }

class AccountState extends Equatable {
  const AccountState({
    this.status = AccountStatus.initial,
    this.profile,
    this.addresses = const [],
    this.defaultAddress,
    this.errorMessage,
  });

  final AccountStatus status;
  final UserProfileEntity? profile;
  final List<AddressEntity> addresses;
  final AddressEntity? defaultAddress;
  final String? errorMessage;

  AccountState copyWith({
    AccountStatus? status,
    UserProfileEntity? profile,
    List<AddressEntity>? addresses,
    AddressEntity? defaultAddress,
    bool clearDefaultAddress = false,
    String? errorMessage,
  }) {
    return AccountState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      addresses: addresses ?? this.addresses,
      defaultAddress: clearDefaultAddress
          ? null
          : (defaultAddress ?? this.defaultAddress),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        profile,
        addresses,
        defaultAddress,
        errorMessage,
      ];
}
