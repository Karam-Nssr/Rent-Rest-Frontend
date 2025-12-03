part of 'profile_cubit.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileImageUpdated extends ProfileState {
  final Uint8List? image;
  ProfileImageUpdated(this.image);
}
