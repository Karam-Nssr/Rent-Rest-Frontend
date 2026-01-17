part of 'owner_create_appartment_cubit.dart';

@immutable
abstract class OwnerCreateAppartmentState {}

class OwnerCreateAppartmentInitial extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentImageChangedState extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentAvailabilityChangedState extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentFurnishedChangedState extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentTypeChangedState extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentCityChangedState extends OwnerCreateAppartmentState {}

class OwnerCreateAppartmentValidationErrorState extends OwnerCreateAppartmentState {
  final String message;
  OwnerCreateAppartmentValidationErrorState(this.message);
}

class CreateAppartmentLoadingState extends OwnerCreateAppartmentState {}

class CreateAppartmentSuccessState extends OwnerCreateAppartmentState {}

class CreateAppartmentFailureState extends OwnerCreateAppartmentState {
  final String message;
  CreateAppartmentFailureState({required this.message});
}
