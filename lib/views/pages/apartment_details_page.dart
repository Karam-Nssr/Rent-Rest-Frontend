import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_event.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_state.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/services/local_notification_service.dart';
import 'package:rent_rest/views/widgets/apartment_book_popup.dart';
import 'package:rent_rest/views/widgets/apartment_header.dart';
import 'package:rent_rest/views/widgets/apartment_info.dart';

class ApartmentDetailPage extends StatefulWidget {
  final int apartmentId;

  const ApartmentDetailPage({super.key, required this.apartmentId});

  @override
  State<ApartmentDetailPage> createState() => _ApartmentDetailPageState();
}

class _ApartmentDetailPageState extends State<ApartmentDetailPage> {
  // for scroll :)

  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApartmentDetailsBloc()
        ..add(LoadFavorites())
        ..add(LoadApartmentDetails(widget.apartmentId)),
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<ApartmentDetailsBloc, ApartmentDetailsState>(
            builder: (context, state) {
              if (state is ApartmentDetailsLoaded) {
                return Text(state.apartment.description);
              }
              return const Text("Apartment Details");
            },
          ),
        ),

        body: BlocBuilder<ApartmentDetailsBloc, ApartmentDetailsState>(
          builder: (context, state) {
            if (state is ApartmentDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ApartmentDetailsError) {
              return Center(child: Text(state.message));
            } else if (state is ApartmentDetailsLoaded) {
              final apt = state.apartment;
              final isFavorite = state.favoriteIds.contains(apt.id);
              return Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //Header : imageSlider + dots
                      ApartmentHeader(
                        images: apt.images,
                        isFavorite: isFavorite,
                        apartmentId: apt.id,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        apt.description,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "\$${(double.parse(apt.price) * 30).toStringAsFixed(2)} / Month",
                            style: const TextStyle(
                              fontSize: 22,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: (() {
                                  switch (apt.type.toLowerCase()) {
                                    case "villa":
                                      return Colors.deepPurple.shade300;
                                    case "suite":
                                      return Colors.teal.shade300;
                                    case "apartment":
                                      return Colors.blue.shade300;
                                    default:
                                      return Colors.grey.shade400;
                                  }
                                })(),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.home_work_rounded,
                                  size: 21,
                                  color: (() {
                                    switch (apt.type.toLowerCase()) {
                                      case "villa":
                                        return Colors.deepPurple.shade400;
                                      case "suite":
                                        return Colors.teal.shade400;
                                      case "apartment":
                                        return Colors.blue.shade400;
                                      default:
                                        return Colors.grey.shade600;
                                    }
                                  })(),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  apt.type.toUpperCase(),
                                  style: TextStyle(
                                    color: (() {
                                      switch (apt.type.toLowerCase()) {
                                        case "villa":
                                          return Colors.deepPurple.shade700;
                                        case "suite":
                                          return Colors.teal.shade700;
                                        case "apartment":
                                          return Colors.blue.shade700;
                                        default:
                                          return Colors.grey.shade700;
                                      }
                                    })(),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          LocalNotificationService.showNotification(
                            RemoteMessage(
                              notification: RemoteNotification(
                                title: 'LOCAL TEST',
                                body:
                                    'If you see this, local notifications work',
                              ),
                            ),
                          );
                        },
                        child: const Text('Test Local Notification'),
                      ),

                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          context.read<BookingBloc>().add(
                            LoadApartmentBookings(
                              widget.apartmentId,
                              statuses: ["booked"],
                            ),
                          );
                          _showBookingsBottomSheet(context, apt.type);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFFE8EEF5,
                          ), // soft bluish-grey
                          foregroundColor: const Color(
                            0xFF1F2A44,
                          ), // deep navy text
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: Color(0xFFCBD5E1),
                              width: 1,
                            ),
                          ),
                        ),
                        child: const Text(
                          "View Existing Bookings",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      //details and info
                      ApartmentInfo(
                        city: apt.city,
                        bedNum: apt.bedNum,
                        bathNum: apt.bathNum,
                        roomNum: apt.roomNum,
                        size: apt.size,
                        description: apt.description,
                        // ownerNumber: apt.ownerNumber,
                        isAvailable: apt.isAvailable,
                        starsAvgRating: apt.starsAvgRating,
                      ),
                    ],
                  ),
                ),

                bottomNavigationBar: ApartmentBookPopup(
                  apartmentId: apt.id,
                  price: apt.price,
                ),
              );
            }
            //if there isnt any thing to return
            return const SizedBox();
          },
        ),
      ),
    );
  }

  void _showBookingsBottomSheet(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.4,
          minChildSize: 0.2,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return BlocBuilder<BookingBloc, BookingState>(
              builder: (context, state) {
                if (state is BookingLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is BookingFailure) {
                  return Center(child: Text("Error: ${state.error}"));
                }

                if (state is BookingLoaded) {
                  final bookings = state.bookings.toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          "Bookings on this ${type.toLowerCase()}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const Divider(height: 1),

                      // List of bookings
                      Expanded(
                        child: bookings.isEmpty
                            ? const Center(
                                child: Text(
                                  "No booked dates yet.",
                                  style: TextStyle(fontSize: 16),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                itemCount: bookings.length,
                                itemBuilder: (context, index) {
                                  final b = bookings[index];
                                  return ListTile(
                                    leading: const Icon(Icons.event_busy),
                                    title: Text(
                                      "${b['startDate']} → ${b['endDate']}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text("Status: booked"),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                }

                return const SizedBox();
              },
            );
          },
        );
      },
    );
  }
}
