part of 'profile_cubit.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

// Get Profile
class GetProfileLoadingState extends ProfileState {}
class GetProfileSuccessState extends ProfileState {}
class GetProfileFailureState extends ProfileState {}
// Get Profile

class ProfileImageUpdated extends ProfileState {
  final Uint8List? image;
  ProfileImageUpdated(this.image);
}
