import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import '../../data/base_url.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginButtonPressed>(_handleLogin);
  }

  Future<void> _handleLogin(
      LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());

    final url = Uri.parse("${BaseUrl.base_url}api/login");

    try {
      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "login": event.login,
          "password": event.password,
        }),
      );
      print("---------------------------------------");
      print(response.statusCode);

      if (response.statusCode == 200) {
        emit(LoginSuccess());
      } else {
        emit(LoginFailure("Invalid Email or Password"));
      }
    } catch (e) {
      emit(LoginFailure("Connection error"));
    }
  }
}
