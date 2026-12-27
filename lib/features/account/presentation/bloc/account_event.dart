part of 'account_bloc.dart';

sealed class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

final class AccountStarted extends AccountEvent {
  const AccountStarted();
}

final class AccountProfileUpdated extends AccountEvent {
  const AccountProfileUpdated({
    required this.fullName,
    required this.phone,
    this.email,
    this.gender,
    this.dateOfBirth,
  });

  final String fullName;
  final String phone;
  final String? email;
  final String? gender;
  final String? dateOfBirth;

  @override
  List<Object?> get props => [fullName, phone, email, gender, dateOfBirth];
}

final class AccountAddressSaved extends AccountEvent {
  const AccountAddressSaved(this.address);

  final AddressEntity address;

  @override
  List<Object?> get props => [address];
}

final class AccountDefaultAddressSet extends AccountEvent {
  const AccountDefaultAddressSet(this.addressId);

  final String addressId;

  @override
  List<Object?> get props => [addressId];
}

final class AccountAddressDeleted extends AccountEvent {
  const AccountAddressDeleted(this.addressId);

  final String addressId;

  @override
  List<Object?> get props => [addressId];
}

final class _AccountProfileLoaded extends AccountEvent {
  const _AccountProfileLoaded(this.profile);

  final UserProfileEntity profile;

  @override
  List<Object?> get props => [profile];
}

final class _AccountAddressesLoaded extends AccountEvent {
  const _AccountAddressesLoaded(this.addresses);

  final List<AddressEntity> addresses;

  @override
  List<Object?> get props => [addresses];
}

final class _AccountDefaultAddressLoaded extends AccountEvent {
  const _AccountDefaultAddressLoaded(this.defaultAddress);

  final AddressEntity? defaultAddress;

  @override
  List<Object?> get props => [defaultAddress];
}

final class _AccountErrorOccurred extends AccountEvent {
  const _AccountErrorOccurred(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
