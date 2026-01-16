import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/register/register_repository.dart';
import 'register_event.dart';
import 'register_state.dart';
import 'dart:convert';
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegisterRepository repository;

  RegisterBloc(this.repository) : super(const RegisterState()) {
    on<SaveAccountData>((e, emit) {
      emit(state.copyWith(
        email: e.email,
        password: e.password,
        role: e.role,
      ));
    });

    on<SaveUserInfo>((e, emit) {
      emit(state.copyWith(
        firstName: e.firstName,
        lastName: e.lastName,
        phone: e.phone,
      ));
    });

    on<SubmitRegistration>(_submit);
  }


  Future<void> _submit(
      SubmitRegistration event,
      Emitter<RegisterState> emit,
      ) async {
    if (state.email == null ||
        state.password == null ||
        state.role == null ||
        state.firstName == null ||
        state.lastName == null ||
        state.phone == null) {
      emit(state.copyWith(error: "Missing required data"));
      return;
    }

    emit(state.copyWith(
      loading: true,
      error: null,
    ));

    try {
      await repository.register(
        email: state.email!,
        password: state.password!,
        role: state.role!,
        firstName: state.firstName!,
        lastName: state.lastName!,
        phone: state.phone!,
        birthday: event.birthday,
        userPhoto: event.userPhoto,
        idPhoto: event.idPhoto,
      );

      emit(state.copyWith(
        loading: false,
        success: true,
      ));

    }  catch (e) {
      String message = "Unexpected error";

      try {
        final raw = e.toString().replaceFirst("Exception: ", "");
        final decoded = jsonDecode(raw);

        if (decoded["errors"] != null) {
          final firstKey = decoded["errors"].keys.first;
          message = decoded["errors"][firstKey][0];
        } else if (decoded["message"] != null) {
          message = decoded["message"];
        }
      } catch (_) {
        message = e.toString();
      }

      emit(state.copyWith(
        loading: false,
        error: message,
      ));
    }

  }
}

