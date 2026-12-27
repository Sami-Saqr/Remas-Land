import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/domain/account_repository.dart';

part 'account_event.dart';
part 'account_state.dart';

/// App-wide BLoC watching user profile and delivery addresses.
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc(this._repository) : super(const AccountState()) {
    on<AccountStarted>(_onStarted);
    on<AccountProfileUpdated>(_onProfileUpdated);
    on<AccountAddressSaved>(_onAddressSaved);
    on<AccountDefaultAddressSet>(_onDefaultAddressSet);
    on<AccountAddressDeleted>(_onAddressDeleted);
    on<_AccountProfileLoaded>(_onProfileLoaded);
    on<_AccountAddressesLoaded>(_onAddressesLoaded);
    on<_AccountDefaultAddressLoaded>(_onDefaultAddressLoaded);
    on<_AccountErrorOccurred>(_onErrorOccurred);
  }

  final AccountRepository _repository;
  StreamSubscription<UserProfileEntity>? _profileSub;
  StreamSubscription<List<AddressEntity>>? _addressesSub;
  StreamSubscription<AddressEntity?>? _defaultAddressSub;

  Future<void> _onStarted(
    AccountStarted event,
    Emitter<AccountState> emit,
  ) async {
    final extras = _repository.getProfileExtras();
    emit(
      state.copyWith(
        status: AccountStatus.loading,
        email: extras.email,
        gender: extras.gender,
        dateOfBirth: extras.dateOfBirth,
      ),
    );
    await _cancelSubscriptions();

    _profileSub = _repository.watchProfile().listen(
      (profile) => add(_AccountProfileLoaded(profile)),
      onError: (Object error) => add(_AccountErrorOccurred(error.toString())),
    );
    _addressesSub = _repository.watchAddresses().listen(
      (addresses) => add(_AccountAddressesLoaded(addresses)),
      onError: (Object error) => add(_AccountErrorOccurred(error.toString())),
    );
    _defaultAddressSub = _repository.watchDefaultAddress().listen(
      (addr) => add(_AccountDefaultAddressLoaded(addr)),
      onError: (Object error) => add(_AccountErrorOccurred(error.toString())),
    );
  }

  Future<void> _onProfileUpdated(
    AccountProfileUpdated event,
    Emitter<AccountState> emit,
  ) async {
    await _repository.updateProfile(
      fullName: event.fullName,
      phone: event.phone,
      email: event.email,
      gender: event.gender,
      dateOfBirth: event.dateOfBirth,
    );
    emit(
      state.copyWith(
        profile: state.profile?.copyWith(
          fullName: event.fullName.trim(),
          phone: event.phone.trim(),
        ),
        email: event.email?.trim() ?? state.email,
        gender: event.gender ?? state.gender,
        dateOfBirth: event.dateOfBirth?.trim() ?? state.dateOfBirth,
      ),
    );
  }

  Future<void> _onAddressSaved(
    AccountAddressSaved event,
    Emitter<AccountState> emit,
  ) async {
    await _repository.saveAddress(event.address);
  }

  Future<void> _onDefaultAddressSet(
    AccountDefaultAddressSet event,
    Emitter<AccountState> emit,
  ) async {
    await _repository.setDefaultAddress(event.addressId);
  }

  Future<void> _onAddressDeleted(
    AccountAddressDeleted event,
    Emitter<AccountState> emit,
  ) async {
    await _repository.deleteAddress(event.addressId);
  }

  void _onProfileLoaded(
    _AccountProfileLoaded event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        status: AccountStatus.loaded,
        profile: event.profile,
      ),
    );
  }

  void _onAddressesLoaded(
    _AccountAddressesLoaded event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        status: AccountStatus.loaded,
        addresses: event.addresses,
      ),
    );
  }

  void _onDefaultAddressLoaded(
    _AccountDefaultAddressLoaded event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        defaultAddress: event.defaultAddress,
        clearDefaultAddress: event.defaultAddress == null,
      ),
    );
  }

  void _onErrorOccurred(
    _AccountErrorOccurred event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        status: AccountStatus.error,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _cancelSubscriptions() async {
    await _profileSub?.cancel();
    await _addressesSub?.cancel();
    await _defaultAddressSub?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelSubscriptions();
    return super.close();
  }
}
