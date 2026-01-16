import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../data/base_url.dart';
import 'apartment_booked_chats_page.dart';

class LandlordChatsPage extends StatefulWidget {
  const LandlordChatsPage({super.key});

  @override
  State<LandlordChatsPage> createState() => _LandlordChatsPageState();
}

class _LandlordChatsPageState extends State<LandlordChatsPage> {
  bool _loading = true;
  List apartments = [];
  String? _token;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    const storage = FlutterSecureStorage();
    _token = await storage.read(key: 'Token');
    await _fetchApartments();
  }

  Future<void> _fetchApartments() async {
    final response = await http.get(
      Uri.parse('${BaseUrl.base_url}api/indexLandLordApartmentsBooks'),
      headers: {
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        apartments = jsonDecode(response.body);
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
        title: Text('My Apartments'.tr()),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : apartments.isEmpty
          ? Center(
        child: Text('No apartments found'.tr()),
      )
          : ListView.builder(
        itemCount: apartments.length,
        itemBuilder: (context, index) {
          final apartment = apartments[index];

          return ListTile(
            leading: const Icon(Icons.apartment),
            title: Text(
              apartment['description'] ??
                  'Apartment #'.tr(args: [
                    apartment['id'].toString()
                  ]),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ApartmentBookedChatsPage(
                    apartmentId: apartment['id'],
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
