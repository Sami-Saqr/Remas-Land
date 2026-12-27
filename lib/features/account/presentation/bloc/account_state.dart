part of 'account_bloc.dart';

enum AccountStatus { initial, loading, loaded, error }

class AccountState extends Equatable {
  const AccountState({
    this.status = AccountStatus.initial,
    this.profile,
    this.email = '',
    this.gender = 'Male',
    this.dateOfBirth = '',
    this.addresses = const [],
    this.defaultAddress,
    this.errorMessage,
  });

  final AccountStatus status;
  final UserProfileEntity? profile;
  final String email;
  final String gender;
  final String dateOfBirth;
  final List<AddressEntity> addresses;
  final AddressEntity? defaultAddress;
  final String? errorMessage;

  AccountState copyWith({
    AccountStatus? status,
    UserProfileEntity? profile,
    String? email,
    String? gender,
    String? dateOfBirth,
    List<AddressEntity>? addresses,
    AddressEntity? defaultAddress,
    bool clearDefaultAddress = false,
    String? errorMessage,
  }) {
    return AccountState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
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
        email,
        gender,
        dateOfBirth,
        addresses,
        defaultAddress,
        errorMessage,
      ];
}
