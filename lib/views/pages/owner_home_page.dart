import 'package:flutter/material.dart';
import 'package:rent_rest/data/apartment.dart';
import 'package:rent_rest/views/pages/add_apartment_page.dart';
import 'package:rent_rest/views/widgets/apartment_card_widget.dart';

class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  final bool hasApartments = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FA),
      appBar: AppBar(
        title: const Text('My Apartments'),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add),
        label: const Text('Add Apartment'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddApartmentPage(),
            ),
          );
        },
      ),

      body: hasApartments ? _apartmentsList() : _emptyState(context),
    );
  }

  // ---------- Empty State ----------
  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment,
              size: 90,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            const Text(
              'No apartments yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Start by adding your first apartment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apartmentsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return ApartmentCardWidget(
          apt: Apartment(
            image: 'https://www.shbarcelona.fr/blog/fr/wp-content/uploads/2016/03/appartement-photo.jpg',
            city: 'London',
            description: 'Description',
            price: '1000',
          ),
        );
      },
    );
  }
}
