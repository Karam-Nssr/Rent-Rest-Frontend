import 'package:equatable/equatable.dart';

abstract class BookingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingLoaded extends BookingState {
  final List<dynamic> bookings;
  BookingLoaded(this.bookings);

  @override
  List<Object?> get props => [bookings];
}

class BookingSuccess extends BookingState {
  final String message;
  BookingSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class BookingFailure extends BookingState {
  final String error;
  BookingFailure(this.error);

  @override
  List<Object?> get props => [error];
}
