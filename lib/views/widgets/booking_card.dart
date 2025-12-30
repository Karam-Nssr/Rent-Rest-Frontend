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

class _BookingCardState extends State<BookingCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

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

  Future<void> _editPendingBookingWithDates(
    DateTime start,
    DateTime end,
  ) async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final url = Uri.parse(
      "${BaseUrl.base_url}api/book/${widget.booking['id']}/pending",
    );

    final res = await http.put(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: {
        "startDate": start.toIso8601String().split('T')[0],
        "endDate": end.toIso8601String().split('T')[0],
      },
    );

    if (!mounted) return;

    print("Status: ${res.statusCode}");
    print("Response: ${res.body}");

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking updated successfully")));
      context.read<BookingBloc>().add(LoadUserBookings());
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to update booking")));
    }
  }

  void _showEditDialog() {
    DateTime startDate = DateTime.parse(widget.booking['startDate']);
    DateTime endDate = DateTime.parse(widget.booking['endDate']);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Edit Booking"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Start date picker
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text("Start: ${startDate.toString().split(' ')[0]}"),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate,
                        firstDate: startDate, // FIXED
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          startDate = picked;
                          if (endDate.isBefore(startDate)) {
                            endDate = startDate;
                          }
                        });
                      }
                    },
                  ),

                  // End date picker
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text("End: ${endDate.toString().split(' ')[0]}"),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: endDate,
                        firstDate: startDate, // FIXED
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
                  onPressed: () {
                    Navigator.pop(context);
                    _editPendingBookingWithDates(startDate, endDate);
                  },
                  child: const Text("Save Changes"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _cancelBooking(int id) async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final url = Uri.parse("${BaseUrl.base_url}api/books/$id/cancel");

    final res = await http.patch(
      url,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );
    if (!mounted) return;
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

  // EDIT LOGIC
  void _editBooking() {
    final status = widget.booking['status'];

    if (status == "pending") {
      _editPendingBooking();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This booking cannot be edited")),
      );
    }
  }

  Future<void> _editPendingBooking() async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final url = Uri.parse(
      "${BaseUrl.base_url}api/book/${widget.booking['id']}/pending",
    );

    try {
      final res = await http.put(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type":
              "application/x-www-form-urlencoded", // ✅ Required for Flutter Web
        },
        body: {
          "startDate": widget.booking['startDate'],
          "endDate": widget.booking['endDate'],
        },
      );

      if (!mounted) return;

      print("Status: ${res.statusCode}");
      print("Response: ${res.body}");

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Booking updated successfully")),
        );
        context.read<BookingBloc>().add(LoadUserBookings());
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to update booking")));
      }
    } catch (e) {
      print("---- ERROR ----");
      print(e);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Network error: $e")));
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
    super.build(context);

    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final status = widget.booking['status'];

    final bool showMenu = status == "pending";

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

                      // MENU ONLY FOR PENDING
                      if (showMenu)
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "edit") {
                              _showEditDialog();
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
                                  Icon(
                                    Icons.cancel,
                                    size: 18,
                                    color: Colors.red,
                                  ),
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
