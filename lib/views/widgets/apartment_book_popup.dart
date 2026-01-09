import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';

class ApartmentBookPopup extends StatelessWidget {
  final int apartmentId;
  final String price;
  final bool isOwner;

  const ApartmentBookPopup({
    Key? key,
    required this.apartmentId,
    required this.price,
    this.isOwner = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isOwner ? SizedBox() : Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: Colors.orange.withValues(alpha: 0.3),
          highlightColor: Colors.orange.withValues(alpha: 0.1),
          onTap: () => _showBookingDialog(context),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.yellow[700],
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Rent Now!!",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "\$$price / day",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBookingDialog(BuildContext context) {
    DateTime? startDate;
    DateTime? endDate;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: context.read<BookingBloc>(),
          child: StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text("Select Rental Period"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Start date picker
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(
                        startDate == null
                            ? "Select Start Date"
                            : "Start: ${startDate!.toLocal().toString().split(' ')[0]}",
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            startDate = picked;
                            if (endDate != null &&
                                endDate!.isBefore(startDate!)) {
                              endDate = null;
                            }
                          });
                        }
                      },
                    ),
                    // End date picker
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(
                        endDate == null
                            ? "Select End Date"
                            : "End: ${endDate!.toLocal().toString().split(' ')[0]}",
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: startDate ?? DateTime.now(),
                          firstDate: startDate ?? DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            endDate = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    onPressed: (startDate != null && endDate != null)
                        ? () async {
                            final start = startDate!.toIso8601String().split(
                              "T",
                            )[0];
                            final end = endDate!.toIso8601String().split(
                              "T",
                            )[0];

                            context.read<BookingBloc>().add(
                              LoadApartmentBookings(apartmentId),
                            );

                            Navigator.pop(context);

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) {
                                return BlocListener<BookingBloc, BookingState>(
                                  listener: (listenerContext, state) async {
                                    if (state is BookingFailure) {
                                      Navigator.pop(listenerContext);
                                      ScaffoldMessenger.of(
                                        listenerContext,
                                      ).showSnackBar(
                                        SnackBar(content: Text(state.error)),
                                      );
                                    }
                                    if (state is BookingSuccess) {
                                      Navigator.pop(listenerContext);
                                      ScaffoldMessenger.of(
                                        listenerContext,
                                      ).showSnackBar(
                                        SnackBar(content: Text(state.message)),
                                      );
                                    }
                                    if (state is BookingLoaded) {
                                      listenerContext.read<BookingBloc>().add(
                                        CreateBooking(
                                          apartmentId: apartmentId,
                                          startDate: start,
                                          endDate: end,
                                        ),
                                      );
                                    }
                                  },
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              },
                            );
                          }
                        : null,
                    child: Text(
                      (startDate != null && endDate != null)
                          ? "Yes, Rent Now (\$${((endDate!.difference(startDate!).inDays + 1) * (double.tryParse(price) ?? 0)).toStringAsFixed(2)})"
                          : "Yes, Rent Now",
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
