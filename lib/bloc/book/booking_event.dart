import 'package:equatable/equatable.dart';

abstract class BookingEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadUserBookings extends BookingEvent {}

class LoadApartmentBookings extends BookingEvent {
  final int apartmentId;
  LoadApartmentBookings(this.apartmentId);

  @override
  List<Object?> get props => [apartmentId];
}
class LoadApartmentBookingsBooked extends BookingEvent {
  final int apartmentId;
  LoadApartmentBookingsBooked(this.apartmentId);

  @override
  List<Object?> get props => [apartmentId];
}

class CreateBooking extends BookingEvent {
  final int apartmentId;
  final String startDate;
  final String endDate;

  CreateBooking({
    required this.apartmentId,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [apartmentId, startDate, endDate];
}

class CancelBooking extends BookingEvent {
  final int bookingId;
  CancelBooking(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class AcceptBooking extends BookingEvent {
  final int bookingId;
  AcceptBooking(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}
