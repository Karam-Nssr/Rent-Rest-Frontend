part of 'update_appartment_cubit.dart';

@immutable
abstract class UpdateAppartmentState {}

class UpdateAppartmentInitial extends UpdateAppartmentState {}

class UpdateAppartmentLoadingState extends UpdateAppartmentState {}

class UpdateAppartmentSuccessState extends UpdateAppartmentState {}

class UpdateAppartmentFailureState extends UpdateAppartmentState {
  final String message;
  UpdateAppartmentFailureState({required this.message});
}

class UpdateAppartmentFurnishedChangedState extends UpdateAppartmentState {}

class UpdateAppartmentCityChangedState extends UpdateAppartmentState {}

class DeleteMediaLoadingState extends UpdateAppartmentState {
  final int mediaId;
  DeleteMediaLoadingState({required this.mediaId});
}

class DeleteMediaSuccessState extends UpdateAppartmentState {
  final int mediaId;
  DeleteMediaSuccessState({required this.mediaId});
}

class DeleteMediaFailureState extends UpdateAppartmentState {
  final int mediaId;
  final String message;
  DeleteMediaFailureState({required this.mediaId, required this.message});
}

class AddAppartmentLoadingState extends UpdateAppartmentState {}

class AddAppartmentSuccessState extends UpdateAppartmentState {}

class AddAppartmentFailureState extends UpdateAppartmentState {
  final String message;
  AddAppartmentFailureState({required this.message});
}
