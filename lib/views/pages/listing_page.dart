import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:rent_rest/bloc/auth/auth_state.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/data/apartment_details_data.dart';
import 'package:rent_rest/views/pages/apartment_details_page.dart';
import 'package:rent_rest/views/widgets/booking_card.dart';
import 'package:rent_rest/views/widgets/favorite_card.dart';
import '../../data/base_url.dart';
import 'package:http/http.dart' as http;

class ListingPage extends StatelessWidget {
  const ListingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Two tabs: Favorites and Bookings
      child: Scaffold(
        appBar: AppBar(
          title: TabBar(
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

class FavoritesPage extends StatefulWidget {
  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with AutomaticKeepAliveClientMixin {
  List<ApartmentDetailsData> favoriteApartments = [];
  bool loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteApartments();
  }

  Future<void> _loadFavoriteApartments() async {
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    // 1. Load favorite IDs
    final favRes = await http.get(
      Uri.parse("${BaseUrl.base_url}api/favorites"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (favRes.statusCode != 200) {
      setState(() => loading = false);
      return;
    }

    final favList = jsonDecode(favRes.body) as List;
    final ids = favList.map((e) => e['id'] as int).toList();

    // 2. Load full apartment details
    List<ApartmentDetailsData> list = [];

    for (final id in ids) {
      final res = await http.get(
        Uri.parse("${BaseUrl.base_url}api/apartment/$id"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (res.statusCode == 200) {
        list.add(ApartmentDetailsData.fromJson(jsonDecode(res.body)));
      }
    }

    setState(() {
      favoriteApartments = list;
      loading = false;
    });
  }

  Future<void> _removeFavorite(int index) async {
    final id = favoriteApartments[index].id;
    final authState = context.read<AuthBloc>().state as AuthAuthenticated;
    final token = authState.token;

    final url = "${BaseUrl.base_url}api/favorites/$id";

    // 1. Remove from backend (same as details page)
    await http.delete(
      Uri.parse(url),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    // 2. Remove from UI instantly
    setState(() {
      favoriteApartments.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (favoriteApartments.isEmpty) {
      return const Center(child: Text("No favorites yet."));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favoriteApartments.length,
      itemBuilder: (context, index) {
        return FavoriteCard(
          apartment: favoriteApartments[index],
          onFavoriteToggle: () => _removeFavorite(index),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ApartmentDetailPage(
                  apartmentId: favoriteApartments[index].id,
                ),
              ),
            );

            _loadFavoriteApartments();
          },
        );
      },
    );
  }
}

class BookingsPage extends StatefulWidget {
  @override
  _BookingsPageState createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print("BookingsPage: loading bookings");
    // Load bookings every time the page becomes active
    context.read<BookingBloc>().add(LoadUserBookings());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (state is BookingFailure) {
            return Center(child: Text("Failed to load bookings"));
          }

          if (state is BookingLoaded) {
            final bookings = state.bookings;

            if (bookings.isEmpty) {
              return Center(child: Text("You have no bookings yet"));
            }

            return ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                return BookingCard(booking: bookings[index]);
              },
            );
          }

          return SizedBox();
        },
      ),
    );
  }
}
