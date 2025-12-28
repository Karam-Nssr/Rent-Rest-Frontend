import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_event.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_state.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';
import 'package:rent_rest/views/widgets/apartment_book_popup.dart';
import 'package:rent_rest/views/widgets/apartment_header.dart';
import 'package:rent_rest/views/widgets/apartment_info.dart';

class ApartmentDetailPage extends StatefulWidget {
  final int apartmentId;

  const ApartmentDetailPage({super.key, required this.apartmentId});

  @override
  State<ApartmentDetailPage> createState() => _ApartmentDetailPageState();
}

class _ApartmentDetailPageState extends State<ApartmentDetailPage> {
  // for scroll :)

  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApartmentDetailsBloc(BlocProvider.of<AuthBloc>(context))
        ..add(LoadFavorites())
        ..add(LoadApartmentDetails(widget.apartmentId)),
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<ApartmentDetailsBloc, ApartmentDetailsState>(
            builder: (context, state) {
              if (state is ApartmentDetailsLoaded) {
                return Text(state.apartment.description);
              }
              return const Text("Apartment Details");
            },
          ),
        ),

        body: BlocBuilder<ApartmentDetailsBloc, ApartmentDetailsState>(
          builder: (context, state) {
            if (state is ApartmentDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ApartmentDetailsError) {
              return Center(child: Text(state.message));
            } else if (state is ApartmentDetailsLoaded) {
              final apt = state.apartment;
              final isFavorite = state.favoriteIds.contains(apt.id);
              return Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //Header : imageSlider + dots
                      ApartmentHeader(
                        images: apt.images,
                        isFavorite: isFavorite,
                        apartmentId: apt.id,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        apt.description,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "\$${(double.parse(apt.price) * 30).toStringAsFixed(2)} / Month",
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(height: 10),

                      //details and info
                      ApartmentInfo(
                        city: apt.city,
                        bedNum: apt.bedNum,
                        bathNum: apt.bathNum,
                        roomNum: apt.roomNum,
                        size: apt.size,
                        description: apt.description,
                        // ownerNumber: apt.ownerNumber,
                        isAvailable: apt.isAvailable,
                        starsAvgRating: apt.starsAvgRating,
                      ),
                    ],
                  ),
                ),

                bottomNavigationBar: ApartmentBookPopup(
                  apartmentId: apt.id,
                  price: apt.price,
                ),
              );
            }
            //if there isnt any thing to return
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
