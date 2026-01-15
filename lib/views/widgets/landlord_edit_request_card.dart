import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rent_rest/data/base_url.dart';
import 'package:rent_rest/utils/token_loader.dart';

class LandlordEditRequestCard extends StatefulWidget {
  final Map apartment;
  final Map book;
  final VoidCallback onReload;
  const LandlordEditRequestCard({
    super.key,
    required this.apartment,
    required this.book,
    required this.onReload,
  });

  @override
  State<LandlordEditRequestCard> createState() =>
      _LandlordEditRequestCardState();
}

class _LandlordEditRequestCardState extends State<LandlordEditRequestCard> {
  Map? tenant;

  @override
  void initState() {
    super.initState();
    _loadTenant();
  }

  Future<void> _loadTenant() async {
    final token = await loadToken();
    if (token == null) return;

    final res = await http.get(
      Uri.parse("${BaseUrl.base_url}api/getUserInfo/${widget.book['user_id']}"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      setState(() {
        tenant = jsonDecode(res.body);
      });
    }
  }

  Future<void> _acceptEdit() async {
    final token = await loadToken();
    if (token == null) return;
    final res = await http.put(
      Uri.parse("${BaseUrl.base_url}api/books/${widget.book['id']}/acceptEdit"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (!mounted) return;

    if (res.statusCode == 200) {
      widget.onReload();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Edit request accepted")));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to accept: ${res.body}")));
    }
  }

  Future<void> _cancelEdit() async {
    final token = await loadToken();
    if (token == null) return;

    final res = await http.put(
      Uri.parse(
        "${BaseUrl.base_url}api/book/${widget.book['id']}/booked/cancel",
      ),
      headers: {"Authorization": "Bearer $token"},
    );
    if (!mounted) return;

    if (res.statusCode == 200) {
      widget.onReload();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Edit request denied")));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to deny: ${res.body}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              widget.apartment['main_image']['path'],
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CITY NAME
                Text(
                  widget.apartment['city'] ?? "Apartment",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // TENANT NAME
                Text(
                  tenant != null
                      ? "Requested by ${tenant!['first_name']} ${tenant!['last_name']}"
                      : "Loading tenant...",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),

                const SizedBox(height: 12),

                // DATE CHANGE
                Row(
                  children: [
                    const Icon(Icons.date_range, size: 18, color: Colors.red),
                    const SizedBox(width: 6),
                    Text(
                      "${widget.book['startDate']} → ${widget.book['endDate']}",
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.red,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.date_range, size: 18, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      "${widget.book['startDateNew'] ?? widget.book['startDate']} → ${widget.book['endDateNew'] ?? widget.book['endDate']}",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ACTION BUTTONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _acceptEdit,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text("Accept"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _cancelEdit,
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text("Deny"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
