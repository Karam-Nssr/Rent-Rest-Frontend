abstract class ApartmentDetailsEvent {}

class LoadApartmentDetails extends ApartmentDetailsEvent {
  final int id;
  LoadApartmentDetails(this.id);
}

class LoadFavorites extends ApartmentDetailsEvent {}

class ToggleFavorite extends ApartmentDetailsEvent {
  final int apartmentId;

  ToggleFavorite(this.apartmentId);
}
