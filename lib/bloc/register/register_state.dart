import 'dart:io';

class RegisterState {
  final bool loading;
  final String? error;

  final String? email;
  final String? password;
  final String? role;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final DateTime? birthday;
  final File? userPhoto;
  final File? idPhoto;

  const RegisterState({
    this.loading = false,
    this.error,
    this.email,
    this.password,
    this.role,
    this.firstName,
    this.lastName,
    this.phone,
    this.birthday,
    this.userPhoto,
    this.idPhoto,
  });

  RegisterState copyWith({
    bool? loading,
    String? error,
    String? email,
    String? password,
    String? role,
    String? firstName,
    String? lastName,
    String? phone,
    DateTime? birthday,
    File? userPhoto,
    File? idPhoto,
  }) {
    return RegisterState(
      loading: loading ?? this.loading,
      error: error,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      birthday: birthday ?? this.birthday,
      userPhoto: userPhoto ?? this.userPhoto,
      idPhoto: idPhoto ?? this.idPhoto,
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

