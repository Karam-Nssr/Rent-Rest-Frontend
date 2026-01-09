import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/base_url.dart';
import 'chat_page.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool _loading = true;
  List bookings = [];

  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: "Token");
    setState(() {
      _token = token;
      _fetchBookings();
    });
  }
  Future<void> _fetchBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final token = _token;

    final response = await http.get(
      Uri.parse('${BaseUrl.base_url}api/indexUserBooking'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    print(response.body);
    print(response.statusCode);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        bookings = data
            .where((b) => b['status'] == 'booked')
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
          ? const Center(
        child: Text('No accepted bookings yet'),
      )
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];

          return ListTile(
            leading: const Icon(Icons.person_pin_rounded),
            title: Text('Apartment #${booking['apartment_id']}'),
            subtitle: const Text('Chat with landlord'),
            trailing: const Icon(Icons.arrow_forward_ios),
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
