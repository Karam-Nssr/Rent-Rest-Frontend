import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rent_rest/views/pages/apartment_details_page.dart';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:rent_rest/views/widgets/apartment_card_widget.dart';
import '../../data/apartment.dart';
import '../../data/base_url.dart';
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
   List<Apartment> fakeApartments = [
     Apartment(
       description: "Luxury apartment with city view",
       price: "1200",
       city: "Damascus",
       image: "https://picsum.photos/600/400?1",
     ),
     Apartment(
       description: "Affordable studio near downtown",
       price: "300",
       city: "Damascus",
       image: "https://picsum.photos/600/400?2",
     ),
     Apartment(
       description: "Spacious family home with garden",
       price: "800",
       city: "Damascus",
       image: "https://picsum.photos/600/400?3",
     ),
   ];
  Future<List<Apartment>> fetchApartments() async {
    final response = await http.get(Uri.parse("${BaseUrl.base_url}api/apartment"));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      print(data);
      return data.map((json) => Apartment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load apartments");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            FilledButton(
              onPressed: () {
                // Navigate to the target page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ApartmentDetailPage(apt:fakeApartments[0])),
                );
              },
              child: Text("Go to Target Page"),
            ),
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
              future:
              fetchApartments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                      child: Text("Error: ${snapshot.error}"));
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