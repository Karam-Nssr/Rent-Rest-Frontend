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
      final res = await http.get(
        Uri.parse("${BaseUrl.base_url}api/apartment/${event.id}"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        print("============Res:$res");
        final jsonData = jsonDecode(res.body);
        final apt = ApartmentDetailsData.fromJson(jsonData);

        final current = state;

        final existingFavorites = current is ApartmentDetailsLoaded
            ? current.favoriteIds
            : <int>[];

        emit(
          ApartmentDetailsLoaded(
            apartment: apt,
            favoriteIds: existingFavorites,
          ),
        );
      } else {
        emit(ApartmentDetailsError("Failed to load apartment"));
      }
    } catch (e) {
      emit(ApartmentDetailsError("Network error"));
    }
  }

  //favorite
  Future<void> _toggleFavorite(
    ToggleFavorite event,
    Emitter<ApartmentDetailsState> emit,
  ) async {
    final current = state;
    if (current is! ApartmentDetailsLoaded) return;

    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) return;

    final token = authState.token;
    final id = event.apartmentId;

    final isFavorite = current.favoriteIds.contains(id);

    final updatedIds = isFavorite
        ? current.favoriteIds.where((x) => x != id).toList()
        : [...current.favoriteIds, id];

    emit(
      ApartmentDetailsLoaded(
        apartment: current.apartment,
        favoriteIds: updatedIds,
      ),
    );

    try {
      final url = "${BaseUrl.base_url}api/favorites/$id";

      final res = isFavorite
          ? await http.delete(
              Uri.parse(url),
              headers: {
                "Authorization": "Bearer $token",
                "Accept": "application/json",
              },
            )
          : await http.post(
              Uri.parse(url),
              headers: {
                "Authorization": "Bearer $token",
                "Accept": "application/json",
              },
            );
    } catch (e) {
      print("Favorite toggle error: $e");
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
      final res = await http.get(
        Uri.parse("${BaseUrl.base_url}api/favorites"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        final favorites = jsonDecode(res.body) as List;
        final favoriteIds = favorites.map((apt) => apt['id'] as int).toList();

        final current = state;
        if (current is ApartmentDetailsLoaded) {
          emit(
            ApartmentDetailsLoaded(
              apartment: current.apartment,
              favoriteIds: favoriteIds,
            ),
          );
        }
      } else {
        emit(ApartmentDetailsError("Failed to load favorites"));
      }
    } catch (e) {
      emit(ApartmentDetailsError("Connection error"));
    }
  }
}
