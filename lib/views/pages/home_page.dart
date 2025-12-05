<<<<<<< HEAD
import 'package:rent_rest/data/constants.dart';
import 'package:rent_rest/views/widgets/container_widget.dart';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:flutter/material.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 10.0,),
            HeroWidget(title: 'Welcome',),
            SizedBox(height: 5.0,),
            ...List.generate(5, (index) {
              return ContainerWidget(
                title:"Basic Layout",description:"The Description NIGGA",
              );
            },)
=======
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import '../../data/apartment.dart';
import 'package:rent_rest/views/pages/details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<List<Apartment>> fetchApartments() async {
    final response = await http.get(Uri.parse("https://apartment-reservations-application.onrender.com/api/apartment"));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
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
            const SizedBox(height: 10),
            const HeroWidget(title: 'Apartments'),
            const SizedBox(height: 10),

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
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailsPage(apartment: apt),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              /*child: Image.network(
                                apt.image,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.cover,
                              ),*/
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(apt.description,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text("${apt.city} • \$${apt.price}"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
          ],
        ),
      ),
    );
  }
}