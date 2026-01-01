import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:rent_rest/bloc/auth/auth_state.dart';
import 'dart:convert';

import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final String baseUrl;
  final AuthBloc authBloc;

  BookingBloc({required this.baseUrl, required this.authBloc})
    : super(BookingInitial()) {
    on<LoadUserBookings>(_onLoadUserBookings);
    on<LoadApartmentBookings>(_onLoadApartmentBookings);
    on<CreateBooking>(_onCreateBooking);
    on<CancelBooking>(_onCancelBooking);
    on<AcceptBooking>(_onAcceptBooking);
    on<LoadApartmentBookingsBooked>(_onLoadApartmentBookingsBooked);
  }

  Future<void> _onLoadUserBookings(
    LoadUserBookings event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;

    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }

    final token = authState.token;
    try {
      final res = await http.get(
        Uri.parse("http://165.227.162.173/api/indexUserBooking"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        emit(BookingLoaded(data));
      } else {
        emit(BookingFailure("Failed to load user bookings"));
      }
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onLoadApartmentBookings(
    LoadApartmentBookings event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }

    final token = authState.token;

    try {
      final url = "${baseUrl}api/indexApartmentBooks/${event.apartmentId}";

      final res = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        emit(BookingLoaded(data));
      } else {
        emit(BookingFailure("Failed to load apartment bookings"));
      }
    } catch (e) {
      print("BookingBloc: exception = $e");
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onLoadApartmentBookingsBooked(
    LoadApartmentBookingsBooked event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }

    final token = authState.token;

    try {
      final url =
          "${baseUrl}api/indexApartmentBookedBooks/${event.apartmentId}";

      final res = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        emit(BookingLoaded(data));
      } else {
        emit(BookingFailure("Failed to load apartment Booked bookings"));
      }
    } catch (e) {
      print("BookingBloc: exception = $e");
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onCreateBooking(
    CreateBooking event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }
    final token = authState.token;

    try {
      final res = await http.post(
        Uri.parse("${baseUrl}api/book"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "apartment_id": event.apartmentId.toString(),
          "startDate": event.startDate,
          "endDate": event.endDate,
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        emit(
          BookingSuccess("Booking request sent. Waiting for admin approval."),
        );
      } else if (res.statusCode == 409) {
        emit(
          BookingFailure(
            "Sorry, the apartment is already booked on that date!!",
          ),
        );
      } else if (res.statusCode == 422) {
        emit(BookingFailure("Sorry, End date must be after start date"));
      } else {
        emit(BookingFailure("Failed to create booking. (${res.statusCode})"));
      }
    } catch (e) {
      emit(BookingFailure("Booking error: ${e.toString()}"));
    }
  }

  Future<void> _onCancelBooking(
    CancelBooking event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }

    final token = authState.token;

    try {
      final res = await http.post(
        Uri.parse("${baseUrl}api/book/${event.bookingId}/cancel"),
        headers: {"Authorization": "Bearer $token"},
      );
      if (res.statusCode == 200) {
        emit(BookingSuccess("Booking cancelled successfully"));
      } else {
        emit(BookingFailure("Failed to cancel booking"));
      }
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onAcceptBooking(
    AcceptBooking event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());
    final authState = authBloc.state;
    if (authState is! AuthAuthenticated) {
      emit(BookingFailure("User not authenticated"));
      return;
    }

    final token = authState.token;

    try {
      final res = await http.post(
        Uri.parse("$baseUrl/api/book/${event.bookingId}/accept"),
        headers: {"Authorization": "Bearer $token"},
      );
      if (res.statusCode == 200) {
        emit(BookingSuccess("Booking accepted successfully"));
      } else {
        emit(BookingFailure("Failed to accept booking"));
      }
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }
}
