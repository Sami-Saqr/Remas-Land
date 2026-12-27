import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/storage/prefs_service.dart';

/// Account role chosen by the user on login.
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
  });

  final bool isLoggedIn;
  final UserAccountType accountType;

  bool get isMarket => accountType == UserAccountType.market;

  AuthState copyWith({
    bool? isLoggedIn,
    UserAccountType? accountType,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      accountType: accountType ?? this.accountType,
    );
  }

  @override
  List<Object?> get props => [isLoggedIn, accountType];
}

/// Manages local authentication session state and selected account role.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._prefs)
      : super(
          AuthState(
            isLoggedIn: _prefs.isLoggedIn(),
            accountType: UserAccountType.fromStorage(_prefs.getAccountType()),
          ),
        );

  final PrefsService _prefs;

  Future<void> setAccountType(UserAccountType accountType) async {
    emit(state.copyWith(accountType: accountType));
    await _prefs.setAccountType(accountType.name);
  }

  Future<void> signIn({UserAccountType? accountType}) async {
    final targetType = accountType ?? state.accountType;
    await _prefs.setAccountType(targetType.name);
    await _prefs.setLoggedIn(true);
    emit(AuthState(isLoggedIn: true, accountType: targetType));
  }

  Future<void> logout() async {
    await _prefs.setLoggedIn(false);
    emit(state.copyWith(isLoggedIn: false));
  }
}
