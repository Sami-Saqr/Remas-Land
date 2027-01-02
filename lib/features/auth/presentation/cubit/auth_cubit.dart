import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/auth/domain/market_business_type.dart';

/// Account role chosen by the user on login or registration.
enum UserAccountType {
  customer,
  market;

  static UserAccountType fromStorage(String value) =>
      value == 'market' ? UserAccountType.market : UserAccountType.customer;
}

/// Authentication and account-role state backed by [PrefsService].
class AuthState extends Equatable {
  const AuthState({
    required this.isLoggedIn,
    this.accountType = UserAccountType.customer,
    this.marketBusinessType,
  });

  final bool isLoggedIn;
  final UserAccountType accountType;
  final MarketBusinessType? marketBusinessType;

  bool get isMarket => accountType == UserAccountType.market;

  AuthState copyWith({
    bool? isLoggedIn,
    UserAccountType? accountType,
    MarketBusinessType? marketBusinessType,
    bool clearMarketBusinessType = false,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      accountType: accountType ?? this.accountType,
      marketBusinessType: clearMarketBusinessType
          ? null
          : (marketBusinessType ?? this.marketBusinessType),
    );
  }

  @override
  List<Object?> get props => [isLoggedIn, accountType, marketBusinessType];
}

/// Manages local authentication session state and selected account role.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._prefs)
    : super(
        AuthState(
          isLoggedIn: _prefs.isLoggedIn(),
          accountType: UserAccountType.fromStorage(_prefs.getAccountType()),
          marketBusinessType: MarketBusinessType.fromStorage(
            _prefs.getMarketBusinessType(),
          ),
        ),
      );

  final PrefsService _prefs;

  Future<void> setAccountType(UserAccountType accountType) async {
    emit(state.copyWith(accountType: accountType));
    await _prefs.setAccountType(accountType.name);
  }

  Future<void> setMarketBusinessType(MarketBusinessType businessType) async {
    emit(
      state.copyWith(
        accountType: UserAccountType.market,
        marketBusinessType: businessType,
      ),
    );
    await _prefs.setAccountType(UserAccountType.market.name);
    await _prefs.setMarketBusinessType(businessType.storageValue);
  }

  Future<void> signIn({UserAccountType? accountType}) async {
    final targetType = accountType ?? state.accountType;
    await _prefs.setAccountType(targetType.name);
    await _prefs.setLoggedIn(true);
    emit(state.copyWith(isLoggedIn: true, accountType: targetType));
  }

  Future<void> logout() async {
    await _prefs.setLoggedIn(false);
    emit(state.copyWith(isLoggedIn: false));
  }
}
