import 'package:equatable/equatable.dart';
import '../../models/auth_user.dart';

enum AuthStatus { unknown, needsSetup, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.loading = false,
    this.error,
  });

  final AuthStatus status;
  final AuthUser? user;

  /// True while a login or setup request is in flight.
  final bool loading;
  final String? error;

  AuthState copyWith({bool? loading}) => AuthState(
        status: status,
        user: user,
        loading: loading ?? this.loading,
      );

  @override
  List<Object?> get props => [status, user, loading, error];
}
