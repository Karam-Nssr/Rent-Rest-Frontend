import 'package:flutter/material.dart';

class ListingPage extends StatelessWidget {
  const ListingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Two tabs: Favorites and Bookings
      child: Scaffold(
        appBar: AppBar(
          title:  TabBar(
            indicatorColor: Colors.red,
            labelColor: Colors.red,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Favorites'),
              Tab(text: 'Bookings'),
            ],
          ),
        ),
        body: TabBarView(children: [FavoritesPage(), BookingsPage()]),
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Your favorite apartments will appear here.'));
  }
}

class BookingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Your bookings will appear here.'));
  }
}
