import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_event.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_state.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:rent_rest/bloc/auth/auth_state.dart';
import 'package:rent_rest/data/apartment_details_data.dart';
import 'dart:convert';
import '../../data/base_url.dart';
import 'package:http/http.dart' as http;

class ApartmentDetailsBloc
    extends Bloc<ApartmentDetailsEvent, ApartmentDetailsState> {
  final AuthBloc authBloc;

  ApartmentDetailsBloc(this.authBloc) : super(ApartmentDetailsInitial()) {
    on<LoadApartmentDetails>(_loadApartment);
    on<ToggleFavorite>(_toggleFavorite);
    on<LoadFavorites>(_loadFavorites);

  }

  Future<void> _loadApartment(
    LoadApartmentDetails event,
    Emitter<ApartmentDetailsState> emit,
  ) async {
    emit(ApartmentDetailsLoading());

    final authState = authBloc.state;

    if (authState is! AuthAuthenticated) {
      emit(ApartmentDetailsError("User not authenticated"));
      return;
    }

    final token = authState.token;
    try {
      final response = await http.get(
        Uri.parse("${BaseUrl.base_url}api/apartment/${event.id}"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        try {
          final jsonData = jsonDecode(response.body);

          final apt = ApartmentDetailsData.fromJson(jsonData);

          emit(ApartmentDetailsLoaded(apt));
        } catch (parseError) {
          emit(ApartmentDetailsError("Parsing error: $parseError"));
        }
      } else {
        emit(
          ApartmentDetailsError(
            "Failed to load apartment: ${response.statusCode}",
          ),
        );
      }
    } catch (networkError) {
      emit(ApartmentDetailsError("Network error: $networkError"));
    }
  }

  //favorite
  Future<void> _toggleFavorite(
    ToggleFavorite event,
    Emitter<ApartmentDetailsState> emit,
  ) async {
    final authState = authBloc.state;

    if (authState is! AuthAuthenticated) {
      emit(ApartmentDetailsError("User not authenticated"));
      return;
    }

    final token = authState.token;

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.base_url}api/favorites/${event.apartmentId}"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      print("FAVORITE RESPONSE: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Favorite updated successfully");
      } else {
        print("Failed to update favorite");
      }
    } catch (e) {
      print("Favorite error: $e");
    }
  }


Future<void> _loadFavorites(
  LoadFavorites event,
  Emitter<ApartmentDetailsState> emit,
) async {
  final authState = authBloc.state;

  if (authState is! AuthAuthenticated) {
    emit(ApartmentDetailsError("User not authenticated"));
    return;
  }

  final token = authState.token;

  try {
    final response = await http.get(
      Uri.parse("${BaseUrl.base_url}api/favorites"),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      },
    );

    print("FAVORITES RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final ids = (json['favorites'] as List)
          .map((item) => item['id'] as int)
          .toList();

      emit(FavoritesLoaded(ids));
    } else {
      emit(ApartmentDetailsError("Failed to load favorites"));
    }
  } catch (e) {
    emit(ApartmentDetailsError("Connection error"));
  }
}
}