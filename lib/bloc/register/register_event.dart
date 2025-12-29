import 'dart:io';

abstract class RegisterEvent {}

class SaveAccountData extends RegisterEvent {
  final String email;
  final String password;
  final String role;

   SaveAccountData({
    required this.email,
    required this.password,
    required this.role,
  });
}


class SaveUserInfo extends RegisterEvent {
  final String firstName;
  final String lastName;
  final String phone;

  SaveUserInfo({
    required this.firstName,
    required this.lastName,
    required this.phone,
  });
}

class SubmitRegistration extends RegisterEvent {
  final File userPhoto;
  final File idPhoto;
  final DateTime birthday;

  SubmitRegistration({
    required this.userPhoto,
    required this.idPhoto,
    required this.birthday,
  });
}

