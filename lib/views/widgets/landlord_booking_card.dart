import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/data/base_url.dart';
import 'package:rent_rest/utils/token_loader.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LandlordBookingCard extends StatelessWidget {
  final Map apartment;
  final Map book;

  const LandlordBookingCard({
    super.key,
    required this.apartment,
    required this.book,
  });

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "booked":
        return Colors.green;
      case "completed":
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  Future<void> _acceptBooking(BuildContext context, int id) async {
    final token = await loadToken();
    if (token == null) return;

    final res = await http.patch(
      Uri.parse("${BaseUrl.base_url}api/books/$id/accept"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Booking accepted")));
      context.read<BookingBloc>().add(LoadLandlordBookings());
    }
  }

  Future<void> _cancelBooking(BuildContext context, int id) async {
    final token = await loadToken();
    if (token == null) return;

    final res = await http.patch(
      Uri.parse("${BaseUrl.base_url}api/books/$id/cancel"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Booking cancelled")));
      context.read<BookingBloc>().add(LoadLandlordBookings());
    }
  }

  Future<void> _showTenantInfo(BuildContext context, int userId) async {
    final token = await loadToken();

    if (token == null) return;

    final res = await http.get(
      Uri.parse("${BaseUrl.base_url}api/getUserInfo/$userId"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (res.statusCode == 200) {
      final tenant = jsonDecode(res.body);

      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: tenant['image'] != null
                      ? NetworkImage(tenant['image'])
                      : null,
                  child: tenant['image'] == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(height: 12),

                Text(
                  "${tenant['first_name']} ${tenant['last_name']}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text("Phone: ${tenant['phone']}"),
                Text("Email: ${tenant['email']}"),
                Text("Birthdate: ${tenant['birthdate']}"),
              ],
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = book['status'];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:
                      apartment['main_image'] != null &&
                          apartment['main_image']['path'] != null
                      ? Image.network(
                          apartment['main_image']['path'],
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

                // RIGHT SIDE
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // TEXT INFO
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  apartment['city'] ?? "Apartment",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 15,
                                    ), 
                                    children: [
                                      const TextSpan(
                                        text: "Price: ",
                                        style: TextStyle(
                                          color: Colors.grey,
                                        ), 
                                      ),
                                      TextSpan(
                                        text: "${book['price']}\$ / day",
                                        style: const TextStyle(
                                          color: Colors.green, 
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "",
                                        style: const TextStyle(
                                          color: Colors.grey, 
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(fontSize: 15),
                                    children: [
                                      TextSpan(
                                        text: "${book['startDate']} ",
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: "→ ",
                                        style: TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "${book['endDate']}",
                                        style: const TextStyle(
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // MENU
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              if (value == "accept") {
                                _acceptBooking(context, book['id']);
                              } else if (value == "cancel") {
                                _cancelBooking(context, book['id']);
                              } else if (value == "info") {
                                _showTenantInfo(context, book['user_id']);
                              }
                            },
                            itemBuilder: (context) {
                              final items = <PopupMenuEntry<String>>[];
                              if (status == "pending") {
                                items.addAll([
                                  const PopupMenuItem(
                                    value: "accept",
                                    child: Row(
                                      children: [
                                        Icon(Icons.check, color: Colors.green),
                                        SizedBox(width: 8),
                                        Text("Accept"),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: "cancel",
                                    child: Row(
                                      children: [
                                        Icon(Icons.close, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text("Cancel"),
                                      ],
                                    ),
                                  ),
                                ]);
                              }
                              items.add(
                                const PopupMenuItem(
                                  value: "info",
                                  child: Row(
                                    children: [
                                      Icon(Icons.person),
                                      SizedBox(width: 8),
                                      Text("Tenant Info"),
                                    ],
                                  ),
                                ),
                              );
                              return items;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // STATUS BADGE IN BOTTOM RIGHT
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(status).withValues(alpha: 0.15),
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
          ),
        ],
      ),
    );
  }
}
