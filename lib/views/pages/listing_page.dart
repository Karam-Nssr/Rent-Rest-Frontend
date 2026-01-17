import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/data/apartment_details_data.dart';
import 'package:rent_rest/utils/token_loader.dart';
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
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: TabBar(
            indicatorColor: Colors.red,
            labelColor: Colors.red,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Favorites'.tr()),
              Tab(text: 'Bookings'.tr()),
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
    setState(() => loading = true);

    final token = await loadToken();
    if (token == null) {
      setState(() => loading = false);
      return;
    }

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

    final token = await loadToken();
    if (token == null) return;

    final url = "${BaseUrl.base_url}api/favorites/$id";

    await http.delete(
      Uri.parse(url),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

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
      return Center(child: Text("No favorites yet.".tr()));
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
            return Center(child: Text("Failed to load bookings".tr()));
          }

          if (state is BookingLoaded) {
            final bookings = List<Map<String, dynamic>>.from(state.bookings);

            // Custom sort: pending → booked → canceled → completed
            const order = {
              "pending": 0,
              "booked": 1,
              "canceled": 2,
              "completed": 3,
            };

            bookings.sort((a, b) {
              final statusA = a['status'] ?? "";
              final statusB = b['status'] ?? "";
              return (order[statusA] ?? 99).compareTo(order[statusB] ?? 99);
            });

            if (bookings.isEmpty) {
              return Center(child: Text("You have no bookings yet".tr()));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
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
