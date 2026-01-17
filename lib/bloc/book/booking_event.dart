import 'package:equatable/equatable.dart';

abstract class BookingEvent extends Equatable {
  @override
  List<Object?> get props => [];
}
class LoadLandlordBookings extends BookingEvent {
  @override
  List<Object?> get props => [];
}

class LoadUserBookings extends BookingEvent {
  @override
  List<Object?> get props => [];
}

class LoadApartmentBookings extends BookingEvent {
  final int apartmentId;
  final List<String>? statuses;

  LoadApartmentBookings( this.apartmentId, {this.statuses});

  @override
  List<Object?> get props => [apartmentId, statuses];
}

class CreateBooking extends BookingEvent {
  final int apartmentId;
  final String startDate;
  final String endDate;
  final String paymentMethod;

  CreateBooking({
    required this.apartmentId,
    required this.startDate,
    required this.endDate,
    required this.paymentMethod,
  });
    @override
  List<Object?> get props => [apartmentId, startDate, endDate,paymentMethod];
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
