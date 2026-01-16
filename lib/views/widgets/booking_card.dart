import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/data/apartment_details_data.dart';
import 'package:rent_rest/utils/token_loader.dart';
import '../../data/base_url.dart';
import 'package:http/http.dart' as http;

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

  Future<void> _submitRating(
    int apartmentId,
    int stars,
    bool hasRated,
    BuildContext dialogContext,
  ) async {
    final token = await loadToken();
    if (token == null) return null;
    final url = Uri.parse(
      "${BaseUrl.base_url}api/apartments/$apartmentId/star",
    );

    final headers = {
      "Authorization": "Bearer $token",
      "Accept": "application/json",
      "Content-Type": "application/x-www-form-urlencoded",
    };

    final body = {"stars": stars.toString()};

    final res = hasRated
        ? await http.put(url, headers: headers, body: body)
        : await http.post(url, headers: headers, body: body);

    Navigator.pop(dialogContext);

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(hasRated ? "Rating updated!".tr() : "Rating submitted!".tr()),
      ),
    );
  }

  Future<void> _editBookedBookingWithEndDate(DateTime end) async {
    final token = await loadToken();
    if (token == null) return;

    final url = Uri.parse(
      "${BaseUrl.base_url}api/book/${widget.booking['id']}/booked",
    );

    final body = {"endDateNew": end.toIso8601String().split('T')[0]};

    final res = await http.put(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: body,
    );

    if (!mounted) return;

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Booking extension request sent".tr())),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to send request: ${res.body}")),
      );
    }
  }

  void _showEditBookedDialog() {
    DateTime endDate = DateTime.parse(widget.booking['endDate']);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Extend Booking".tr()),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text("End: ${endDate.toString().split(' ')[0]}"),
                    onTap: () async {
                      // Current booking end date
                      final currentEndDate = DateTime.parse(
                        widget.booking['endDate'],
                      );
                      final minExtendDate = currentEndDate.add(
                        const Duration(days: 1),
                      );
                      final safeLastDate =
                          DateTime(2100).isBefore(minExtendDate)
                          ? minExtendDate.add(
                              const Duration(days: 365),
                            )
                          : DateTime(2100);

                      final picked = await showDatePicker(
                        context: context,
                        initialDate: minExtendDate,
                        firstDate: minExtendDate,
                        lastDate: safeLastDate,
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
                  child: Text("Cancel".tr()),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _editBookedBookingWithEndDate(endDate);
                  },
                  child: Text("Send Request".tr()),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<int?> fetchUserRating(int apartmentId) async {
    final token = await loadToken();
    if (token == null) return null;
    final url = Uri.parse(
      "${BaseUrl.base_url}api/apartments/$apartmentId/mystar",
    );

    final res = await http.get(
      url,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return int.tryParse(data['stars'].toString());
    } else if (res.statusCode == 420) {
      return null;
    } else {
      print("Error: ${res.statusCode} ${res.body}");
      return null;
    }
  }

  Future<void> _loadApartment() async {
    final token = await loadToken();
    if (token == null) return null;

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
    final token = await loadToken();
    if (token == null) return null;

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

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking updated successfully".tr())));
      context.read<BookingBloc>().add(LoadUserBookings());
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to update booking".tr())));
    }
  }

  void _showRatingPopup(
    BuildContext context,
    int apartmentId,
    bool hasRated,
    int previousStars,
  ) {
    int selectedStars = previousStars;
    int hoveredStars = 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Rate This Apartment".tr()),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starIndex = index + 1;
                      final isFilled =
                          starIndex <=
                          (selectedStars > 0 ? selectedStars : hoveredStars);
                      return MouseRegion(
                        onEnter: (_) => setState(() {
                          hoveredStars = starIndex;
                        }),
                        onExit: (_) => setState(() {
                          hoveredStars = 0;
                        }),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            selectedStars = starIndex;
                          }),
                          child: Icon(
                            starIndex <=
                                    (hoveredStars > 0
                                        ? hoveredStars
                                        : selectedStars)
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 32,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: selectedStars > 0
                        ? () => _submitRating(
                            apartmentId,
                            selectedStars,
                            hasRated,
                            dialogContext,
                          )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: Text("Submit Rating".tr()),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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
              title: Text("Edit Booking".tr()),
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
                        firstDate: startDate,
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
                        firstDate: startDate,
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
                  child: Text("Cancel".tr()),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _editPendingBookingWithDates(startDate, endDate);
                  },
                  child: Text("Save Changes".tr()),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _cancelBooking(int id) async {
    final token = await loadToken();
    if (token == null) return null;

    final url = Uri.parse("${BaseUrl.base_url}api/books/$id/cancel");

    final res = await http.patch(
      url,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );
    if (!mounted) return;
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Booking canceled successfully".tr())),
      );

      context.read<BookingBloc>().add(LoadUserBookings());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr("Failed to cancel booking", args: [res.statusCode.toString()]),
          ),
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return const Color(0xFFF4A259);
      case "booked":
        return const Color(0xFF4CAF50);
      case "canceled":
        return const Color(0xFFE57373);
      case "completed":
        return const Color(0xFF64B5F6);
      default:
        return const Color(0xFF78909C);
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
    final isCompleted = widget.booking['status'] == 'completed';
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

                      // MENU for pending or booked
                      if (status == "pending" || status == "booked")
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "edit" && status == "pending") {
                              _showEditDialog(); // edit start+end
                            } else if (value == "cancel" &&
                                status == "pending") {
                              _cancelBooking(widget.booking['id']);
                            } else if (value == "extend" &&
                                status == "booked") {
                              _showEditBookedDialog(); // edit end only
                            }
                          },
                          itemBuilder: (context) {
                            if (status == "pending") {
                              return [
                                PopupMenuItem(
                                  value: "edit",
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, size: 18),
                                      SizedBox(width: 8),
                                      Text("Edit".tr()),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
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
                                        "Cancel".tr(),
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ];
                            } else if (status == "booked") {
                              return [
                                PopupMenuItem(
                                  value: "extend",
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.date_range,
                                        size: 18,
                                        color: Colors.green,
                                      ),
                                      SizedBox(width: 8),
                                      Text("Extend Booking".tr()),
                                    ],
                                  ),
                                ),
                              ];
                            }
                            return [];
                          },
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
                  if (isCompleted)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0, right: 12),
                        child: FutureBuilder<int?>(
                          future: fetchUserRating(apartment!.id),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator();
                            }

                            final userRating = snapshot.data;
                            final hasRated = userRating != null;

                            return ElevatedButton.icon(
                              onPressed: () => _showRatingPopup(
                                context,
                                apartment!.id,
                                hasRated,
                                userRating ?? 0,
                              ),
                              icon: const Icon(Icons.star_rate, size: 18),
                              label: Text(
                                hasRated ? "Edit Rating".tr() : "Rate Apartment".tr(),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff37474f),
                                foregroundColor: const Color(0xFFFFD700),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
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
