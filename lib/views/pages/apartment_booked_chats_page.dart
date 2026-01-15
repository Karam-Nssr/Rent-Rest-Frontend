import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../data/base_url.dart';
import 'chat_page.dart';

class ApartmentBookedChatsPage extends StatefulWidget {
  final int apartmentId;

  const ApartmentBookedChatsPage({
    super.key,
    required this.apartmentId,
  });

  @override
  State<ApartmentBookedChatsPage> createState() =>
      _ApartmentBookedChatsPageState();
}

class _ApartmentBookedChatsPageState extends State<ApartmentBookedChatsPage> {
  bool _loading = true;
  List bookings = [];
  String? _token;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    const storage = FlutterSecureStorage();
    _token = await storage.read(key: 'Token');
    await _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    final response = await http.get(
      Uri.parse(
          '${BaseUrl.base_url}api/indexApartmentBooks/${widget.apartmentId}'),
      headers: {
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        bookings = data
            .where((b) =>
        b['apartment_id'] == widget.apartmentId &&
            b['status'] == 'booked')
            .toList();
        _loading = false;
      });
    } else {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Booked Chats'.tr()),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
          ? Center(
        child: Text('No bookings for this apartment'.tr()),
      )
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];

          return ListTile(
            leading: const Icon(Icons.person),
            title: Text(
              'Booking #'.tr(args: [booking['id'].toString()]),
            ),
            subtitle: Text(
              'Tenant ID:'.tr(args: [booking['user_id'].toString()]),
            ),
            trailing: const Icon(Icons.chat),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(
                    bookingId: booking['id'],
                    isAccepted: true,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
