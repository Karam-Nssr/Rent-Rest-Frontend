import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String login;
  final String password;

  AuthLoginRequested(this.login, this.password);

  @override
  List<Object?> get props => [login, password];
}

class AuthCheckStatus extends AuthEvent {}

class AuthLogoutRequested extends AuthEvent {}
class AuthPollStatus extends AuthEvent {}
