import 'package:flutter/material.dart';
import '../../data/apartment.dart';

class DetailsPage extends StatelessWidget {
  final Apartment apartment;

  const DetailsPage({super.key, required this.apartment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(apartment.description)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              "https://apartment-reservations-application.onrender.com/storage/"+apartment.image,
              //"https://apartment-reservations-application.onrender.com/storage/apartments/fr1HSurf12EEwsbzWlCYsKynATS6kn8xXDcPAdak.jpg",
              width: double.infinity,
              height: 320,
              fit: BoxFit.fill,
            ),
            const SizedBox(height: 20),
            Text(apartment.description, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Location: ${apartment.city}", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text("Price: \$${apartment.price}", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Text(apartment.description),
          ],
        ),
      ),
    );
  }
}
