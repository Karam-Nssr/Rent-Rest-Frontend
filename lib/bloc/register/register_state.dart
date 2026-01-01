import 'dart:io';

class RegisterState {
  final bool loading;
  final bool success;
  final String? error;

  final String? email;
  final String? password;
  final String? role;
  final String? firstName;
  final String? lastName;
  final String? phone;

  const RegisterState({
    this.loading = false,
    this.success = false,
    this.error,
    this.email,
    this.password,
    this.role,
    this.firstName,
    this.lastName,
    this.phone,
  });

  RegisterState copyWith({
    bool? loading,
    bool? success,
    String? error,
    String? email,
    String? password,
    String? role,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    return RegisterState(
      loading: loading ?? this.loading,
      success: success ?? this.success,
      error: error,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
    );
  }
}

class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {
  const RegisterSuccess();
}
class RegisterFailure extends RegisterState {
  final String message;
  RegisterFailure(this.message);
}

