import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:rent_rest/bloc/auth/auth_state.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/data/apartment_details_data.dart';
import '../../data/base_url.dart';

class BookingCard extends StatefulWidget {
  final Map booking;

  const BookingCard({required this.booking});

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  ApartmentDetailsData? apartment;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadApartment();
  }

  Future<void> _loadApartment() async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final res = await http.get(
      Uri.parse(
        "${BaseUrl.base_url}api/apartment/${widget.booking['apartment_id']}",
      ),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (!mounted) return;

    if (res.statusCode == 200) {
      setState(() {
        apartment = ApartmentDetailsData.fromJson(jsonDecode(res.body));
        loading = false;
      });
    }
  }

  Future<void> _cancelBooking(int id) async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final url = Uri.parse("${BaseUrl.base_url}api/books/$id/cancel");

    final res = await http.patch(
      url,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    print("Status Code: ${res.statusCode}");
    print("Response Body: ${res.body}");

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Booking canceled successfully")),
      );

      context.read<BookingBloc>().add(LoadUserBookings());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to cancel booking: ${res.statusCode}")),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "booked":
        return Colors.green;
      case "canceled":
        return Colors.red;
      case "old":
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final status = widget.booking['status'];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: apartment!.images.isNotEmpty
                  ? Image.network(
                      apartment!.images.first,
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 110,
                      height: 110,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.home, size: 40),
                    ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          apartment!.city,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == "edit") {
                            // TODO: edit
                          } else if (value == "cancel") {
                            _cancelBooking(widget.booking['id']);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: "edit",
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 18),
                                SizedBox(width: 8),
                                Text("Edit"),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: "cancel",
                            child: Row(
                              children: [
                                Icon(Icons.cancel, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text(
                                  "Cancel",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // DATES
                  Text(
                    "${widget.booking['startDate']} → ${widget.booking['endDate']}",
                    style: TextStyle(color: Colors.grey.shade700),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: _statusColor(status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
