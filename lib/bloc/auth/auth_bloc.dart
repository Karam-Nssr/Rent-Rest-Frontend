import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:rent_rest/bloc/auth/profile_repository.dart';
import '../../data/base_url.dart';
import 'auth_event.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FlutterSecureStorage storage;
  final ProfileRepository profileRepo;
  final AuthRepository authRepo;

  AuthBloc({
    required this.profileRepo,
    required this.authRepo,
    FlutterSecureStorage? storage,
  }) : storage = storage ?? const FlutterSecureStorage(),
       super(AuthInitial()) {
    on<AuthCheckStatus>(_checkStatus);
    on<AuthLoginRequested>(_login);
    on<AuthLogoutRequested>(_logout);
    on<AuthPollStatus>(_pollStatus);
  }

  Future<void> _checkStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final token = await storage.read(key: "Token");
      if (token == null || token.isEmpty) {
        emit(AuthUnauthenticated());
        return;
      }

      final profile = await profileRepo.getProfile(token);

      if (profile.status == 'pending') {
        emit(AuthPending());
        return;
      }

      if (profile.status == 'active') {
        if (profile.role == 'tenant') {
          emit(AuthTenantAuthenticated());
        } else if(profile.role == 'landlord'){
          emit(AuthLandlordAuthenticated());
        }else{
          emit(AuthUnauthenticated());
        }
        return;
      }

      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _pollStatus(
    AuthPollStatus event,
    Emitter<AuthState> emit,
  ) async {
    await _checkStatus(AuthCheckStatus(), emit);
  }

  Future<void> _login(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final url = Uri.parse("${BaseUrl.base_url}api/login");

    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"login": event.login, "password": event.password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['Token'];
        final userId = data['User']['id'];
        await storage.write(key: "Token", value: token);
        await storage.write(key: "userId", value: userId.toString());
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          await http.post(
            Uri.parse("${BaseUrl.base_url}api/fcm-token"),
            headers: {
              "Authorization": "Bearer $token",
              "Content-Type": "application/json",
            },
            body: jsonEncode({"fcm_token": fcmToken}),
          );
        }

        add(AuthCheckStatus());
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
    try {
      final token = await storage.read(key: "Token");

      if (token != null) {
        await http.post(
          Uri.parse("${BaseUrl.base_url}api/logout"),
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        );
      }
    } catch (e) {
    } finally {
      await storage.delete(key: "Token");
      emit(AuthUnauthenticated());
    }
  }
}
