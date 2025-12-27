part of 'owner_create_appartment_cubit.dart';

@immutable
sealed class OwnerCreateAppartmentState {}

final class OwnerCreateAppartmentInitial extends OwnerCreateAppartmentState {}

class CreateAppartmentLoadingState extends OwnerCreateAppartmentState {}
class CreateAppartmentSuccessState extends OwnerCreateAppartmentState {}
class CreateAppartmentFailureState extends OwnerCreateAppartmentState {}
