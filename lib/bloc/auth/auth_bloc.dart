import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../data/base_url.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final storage = FlutterSecureStorage();

  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckStatus>(_checkStatus);
    on<AuthLoginRequested>(_login);
    on<AuthLogoutRequested>(_logout);
  }

  Future<void> _checkStatus(
      AuthCheckStatus event,
      Emitter<AuthState> emit,
      ) async {
    final token = await storage.read(key: "token");

    if (token != null && token.isNotEmpty) {
      emit(AuthAuthenticated(token));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _login(
      AuthLoginRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final url = Uri.parse("${BaseUrl.base_url}api/login");

    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "login": event.login,
          "password": event.password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data["token"]; // adjust if backend returns differently

        await storage.write(key: "token", value: token);

        emit(AuthAuthenticated(token));
      } else {
        emit(AuthFailure("Invalid Email or Password"));
      }
    } catch (e) {
      emit(AuthFailure("Connection Error"));
    }
  }

  Future<void> _logout(
      AuthLogoutRequested event,
      Emitter<AuthState> emit,
      ) async {
    await storage.delete(key: "token");
    emit(AuthUnauthenticated());
  }
}
