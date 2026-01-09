part of 'owner_apartment_cubit.dart';

@immutable
sealed class OwnerApartmentState {}

final class OwnerApartmentInitial extends OwnerApartmentState {}

class GetAppartmentLoadingState extends OwnerApartmentState {}
class GetAppartmentSuccessState extends OwnerApartmentState {}
class GetAppartmentFailureState extends OwnerApartmentState {}

class DeleteAppartmentLoadingState extends OwnerApartmentState {}
class DeleteAppartmentSuccessState extends OwnerApartmentState {}
class DeleteAppartmentFailureState extends OwnerApartmentState {}

class GetCitiesLoadingState extends OwnerApartmentState {}
class GetCitiesSuccessState extends OwnerApartmentState {}
class GetCitiesFailureState extends OwnerApartmentState {}
