part of 'profile_cubit.dart';

@immutable
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileImageUpdated extends ProfileState {
  final Uint8List? image;
  ProfileImageUpdated(this.image);
}

class ChangeImageLoadingState extends ProfileState {}

class ChangeImageSuccessState extends ProfileState {}

class ChangeImageFailureState extends ProfileState {
  final String message;
  ChangeImageFailureState(this.message);
}

class GetProfileLoadingState extends ProfileState {}

class GetProfileSuccessState extends ProfileState {}

class GetProfileFailureState extends ProfileState {}
