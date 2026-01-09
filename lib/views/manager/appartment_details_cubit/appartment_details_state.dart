part of 'appartment_details_cubit.dart';

@immutable
abstract class AppartmentDetailsState {}

class AppartmentDetailsInitial extends AppartmentDetailsState {}

class AppartmentDetailsLoadingState extends AppartmentDetailsState {}

class AppartmentDetailsSuccessState extends AppartmentDetailsState {
  final ApartmentDetailsModel details;
  AppartmentDetailsSuccessState({required this.details});
}

class AppartmentDetailsFailureState extends AppartmentDetailsState {
  final String message;
  AppartmentDetailsFailureState({required this.message});
}
