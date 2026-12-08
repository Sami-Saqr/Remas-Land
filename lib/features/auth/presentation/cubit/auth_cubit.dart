import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/core/storage/prefs_service.dart';

/// Authentication state backed by [PrefsService].
class AuthState extends Equatable {
  const AuthState({required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  List<Object?> get props => [isLoggedIn];
}

/// Manages local authentication session state.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._prefs) : super(AuthState(isLoggedIn: _prefs.isLoggedIn()));

  final PrefsService _prefs;

  Future<void> signIn() async {
    await _prefs.setLoggedIn(true);
    emit(const AuthState(isLoggedIn: true));
  }

  Future<void> logout() async {
    await _prefs.setLoggedIn(false);
    emit(const AuthState(isLoggedIn: false));
  }
}
