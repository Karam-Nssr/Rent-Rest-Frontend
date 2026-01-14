import 'package:flutter/material.dart';
import 'package:rent_rest/views/pages/landlord_edit_request_page.dart';
import 'package:rent_rest/views/widgets/landlord_booking_tab.dart';

class LandlordBookingsPage extends StatelessWidget {
  const LandlordBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          tabs: [
            Tab(text: "Booking Requests"),
            Tab(text: "Edit Requests"),
          ],
        ),

        body: const TabBarView(
          children: [
            LandlordBookingTab(), // Pending, Booked, Completed
            LandlordEditRequestPage(),
          ],
        ),
      ),
    );
  }
}
