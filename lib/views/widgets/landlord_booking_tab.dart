import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/views/widgets/landlord_booking_card.dart';

class LandlordBookingTab extends StatefulWidget {
  const LandlordBookingTab({super.key});

  @override
  State<LandlordBookingTab> createState() => _LandlordBookingTabState();
}

class _LandlordBookingTabState extends State<LandlordBookingTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<BookingBloc>().add(LoadLandlordBookings());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        if (state is BookingLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BookingFailure) {
          return Center(child: Text("Failed to load bookings".tr()));
        }

        if (state is BookingLoaded) {
          final bookings = List<Map>.from(state.bookings);

          // Custom sort: pending → booked → completed
          const order = {"pending": 0, "booked": 1, "completed": 2};

          bookings.sort((a, b) {
            final statusA = a['book']['status'] ?? "";
            final statusB = b['book']['status'] ?? "";
            return (order[statusA] ?? 99).compareTo(order[statusB] ?? 99);
          });

          if (bookings.isEmpty) {
            return Center(child: Text("No booking requests yet".tr()));
          }

          // return ListView.builder(
          //   padding: const EdgeInsets.all(12),
          //   itemCount: bookings.length,
          //   itemBuilder: (context, index) {
          //     final booking = bookings[index];
          //     return LandlordBookingCard(
          //       apartment: booking['apartment'],
          //       book: booking['book'],
          //     );
          //   },
          // );
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final apartment = booking['apartment'] as Map<String, dynamic>?;
              final book = booking['book'] as Map<String, dynamic>?;

              if (apartment == null || book == null) {
                return const SizedBox();
              }

              return LandlordBookingCard(
                apartment: apartment,
                book: book,
              );
            },
          );

        }

        return const SizedBox();
      },
    );
  }
}
