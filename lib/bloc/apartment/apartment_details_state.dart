import 'package:rent_rest/data/apartment_details_data.dart';

abstract class ApartmentDetailsState {}

class ApartmentDetailsInitial extends ApartmentDetailsState {}

class ApartmentDetailsLoading extends ApartmentDetailsState {}

class ApartmentDetailsLoaded extends ApartmentDetailsState {
  final ApartmentDetailsData apartment;
  final List<int> favoriteIds;

  ApartmentDetailsLoaded({required this.apartment, required this.favoriteIds});
}

class ApartmentDetailsError extends ApartmentDetailsState {
  final String message;
  ApartmentDetailsError(this.message);
}

class FavoritesLoaded extends ApartmentDetailsState {
  final List<int> favoriteIds;
  FavoritesLoaded(this.favoriteIds);
}
