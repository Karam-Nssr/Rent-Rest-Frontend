import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:rent_rest/views/widgets/apartment_card_widget.dart';
import '../../data/apartment.dart';
import '../../data/base_url.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<String, bool> _filters = {
    'Price': false,
    'Size': false,
    'Rating': false,
  };

  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: "Token");
    print(token);
    setState(() {
      _token = token;
    });
  }

  Future<List<Apartment>> fetchApartments() async {
    if (_token == null) {
      throw Exception("User token not found");
    }

    final response = await http.get(
      Uri.parse("${BaseUrl.base_url}api/apartment"),
      headers: {
        "Authorization": "Bearer $_token",
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<dynamic> data = jsonData['data'];
      print(data);
      return data.map((json) => Apartment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load apartments");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_token == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            const HeroWidget(title: 'Apartments'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _filters.keys.map((String filterName) {
                return FilterChip(
                  label: Text(filterName),
                  selected: _filters[filterName]!,
                  onSelected: (bool value) {
                    setState(() {
                      _filters[filterName] = value;
                    });
                  },
                  selectedColor: Colors.teal.shade200,
                  checkmarkColor: Colors.teal,
                );
              }).toList(),
            ),
            FutureBuilder<List<Apartment>>(
              future: fetchApartments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No apartments found"));
                }

                final apartments = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: apartments.length,
                  itemBuilder: (context, index) {
                    final apt = apartments[index];
                    return ApartmentCardWidget(apt: apt);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
