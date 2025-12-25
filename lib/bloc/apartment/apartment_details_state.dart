import 'package:rent_rest/data/apartment_details_data.dart';

abstract class ApartmentDetailsState {}

class ApartmentDetailsInitial extends ApartmentDetailsState {}

class ApartmentDetailsLoading extends ApartmentDetailsState {}

class ApartmentDetailsLoaded extends ApartmentDetailsState {
  final ApartmentDetailsData apartment;
  ApartmentDetailsLoaded(this.apartment);
}

class ApartmentDetailsError extends ApartmentDetailsState {
  final String message;
  ApartmentDetailsError(this.message);
}
class FavoritesLoaded extends ApartmentDetailsState {
  final List<int> favoriteIds; // or List<ApartmentDetailsData> if you want full data
  FavoritesLoaded(this.favoriteIds);
}