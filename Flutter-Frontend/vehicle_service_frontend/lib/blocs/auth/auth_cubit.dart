import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../../services/token_storage.dart';
import '../common.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._api, this._storage) : super(const AuthState()) {
    _api.onUnauthorized = _onSessionExpired;
  }

  final ApiService _api;
  final TokenStorage _storage;

  /// Called once on app start: re-use a saved token if it is still valid.
  Future<void> restoreSession() async {
    try {
      if (await _api.isSetupRequired()) {
        await _storage.clear();
        emit(const AuthState(status: AuthStatus.needsSetup));
        return;
      }
    } catch (_) {
      // Server not reachable: carry on, the login screen will show the error.
    }
    final token = await _storage.readToken();
    if (token == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }
    _api.setToken(token);
    try {
      final user = await _api.me();
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } catch (_) {
      _api.setToken(null);
      await _storage.clear();
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> completeSetup(
      String shopName, String username, String password) async {
    emit(state.copyWith(loading: true));
    try {
      await _api.completeSetup(shopName, username, password);
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } catch (e) {
      emit(AuthState(status: AuthStatus.needsSetup, error: errorText(e)));
    }
  }

  Future<void> login(String username, String password) async {
    emit(state.copyWith(loading: true));
    try {
      final result = await _api.login(username.trim(), password);

      // Only admins can use the app.
      if (!result.user.isAdmin) {
        emit(const AuthState(
          status: AuthStatus.unauthenticated,
          error: 'Only admins can sign in.',
        ));
        return;
      }

      _api.setToken(result.token);
      await _storage.saveToken(result.token);
      emit(AuthState(status: AuthStatus.authenticated, user: result.user));
    } catch (e) {
      emit(AuthState(
        status: AuthStatus.unauthenticated,
        error: errorText(e),
      ));
    }
  }

  Future<void> logout({String? message}) async {
    _api.setToken(null);
    emit(AuthState(status: AuthStatus.unauthenticated, error: message));
    await _storage.clear();
  }

  void _onSessionExpired() {
    if (state.status != AuthStatus.authenticated) return;
    logout(message: 'Session expired. Please sign in again.');
  }
}
