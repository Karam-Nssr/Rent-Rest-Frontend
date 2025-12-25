import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_event.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_state.dart';
import 'package:rent_rest/bloc/auth/auth_bloc.dart';

class ApartmentDetailPage extends StatefulWidget {
  final int apartmentId;

  const ApartmentDetailPage({super.key, required this.apartmentId});

  @override
  State<ApartmentDetailPage> createState() => _ApartmentDetailPageState();
}

class _ApartmentDetailPageState extends State<ApartmentDetailPage> {
  // for scroll :)
  final CarouselSliderController controller = CarouselSliderController();

  bool isFavorite = false;
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ApartmentDetailsBloc(BlocProvider.of<AuthBloc>(context))
            ..add(LoadApartmentDetails(widget.apartmentId)), // <-- FIXED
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

              return Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          CarouselSlider(
                            items: apt.images.map((path) {
                              return Image.network(
                                path,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              );
                            }).toList(),
                            carouselController: controller,
                            options: CarouselOptions(
                              height: 250,
                              autoPlay: false,
                              enableInfiniteScroll: true,
                              enlargeCenterPage: true,
                              viewportFraction: 1.0,
                              onPageChanged: (index, reason) {
                                setState(() {
                                  currentPage = index;
                                });
                              },
                            ),
                          ),

                          // Left arrow
                          Positioned(
                            left: 10,
                            top: 100,
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.grey,
                                size: 28,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (currentPage > 0) {
                                    currentPage--;
                                    controller.animateToPage(
                                      currentPage,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  } else {
                                    currentPage = apt.images.length - 1;
                                    controller.animateToPage(
                                      currentPage,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                });
                              },
                            ),
                          ),

                          // Right arrow
                          Positioned(
                            right: 10,
                            top: 100,
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.grey,
                                size: 28,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (currentPage < apt.images.length - 1) {
                                    currentPage++;
                                    controller.animateToPage(
                                      currentPage,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  } else {
                                    currentPage = 0;
                                    controller.animateToPage(
                                      currentPage,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                });
                              },
                            ),
                          ),

                          // heart favorite
                          Positioned(
                            top: 6,
                            right: 6,
                            child: IconButton(
                              icon: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : Colors.black,
                                  size: 28,
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  context.read<ApartmentDetailsBloc>().add(
                                    LoadFavorites(),
                                  );
                                  isFavorite = !isFavorite;
                                });

                                context.read<ApartmentDetailsBloc>().add(
                                  ToggleFavorite(apt.id, isFavorite),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      //scroll dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          apt.images.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            //when active it gets bigger and blue
                            width: currentPage == index ? 12 : 8,
                            height: currentPage == index ? 12 : 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: currentPage == index
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                          ),
                        ),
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

                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  apt.city,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //Features
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              buildFeature(Icons.bed, "${apt.bedNum} Beds"),
                              buildFeature(
                                Icons.bathtub,
                                "${apt.bathNum} Baths",
                              ),
                              buildFeature(
                                Icons.meeting_room,
                                "${apt.roomNum} Rooms",
                              ),
                              buildFeature(Icons.square_foot, "${apt.size} m²"),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //Description
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            apt.description,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //Owner
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(Icons.phone, color: Colors.blue),
                              const SizedBox(width: 8),
                              Text(
                                // "Owner Contact: ${apt.ownerNumber}",
                                "Owner Contact: 0943224526",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      //Availability
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              Icon(
                                apt.isAvailable
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: apt.isAvailable
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Status: ${apt.isAvailable ? "Available" : "Booked"}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: apt.isAvailable
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              //Stars
                              buildStarRow(apt.starsAvgRating),
                              const SizedBox(width: 8),
                              Text(
                                "${apt.starsAvgRating} / 5",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: getStarColor(apt.starsAvgRating),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                bottomNavigationBar: Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 24,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      splashColor: Colors.orange.withOpacity(0.3),
                      highlightColor: Colors.orange.withOpacity(0.1),
                      onTap: () {
                        DateTime? startDate;
                        DateTime? endDate;

                        showDialog(
                          context: context,
                          builder: (context) {
                            return StatefulBuilder(
                              builder: (context, setState) {
                                return AlertDialog(
                                  title: const Text("Select Rental Period"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Start date picker
                                      ListTile(
                                        leading: const Icon(
                                          Icons.calendar_today,
                                        ),
                                        title: Text(
                                          startDate == null
                                              ? "Select Start Date"
                                              : "Start: ${startDate!.toLocal().toString().split(' ')[0]}",
                                        ),
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                          if (picked != null) {
                                            setState(() {
                                              startDate = picked;
                                              // If endDate is before startDate, reset it
                                              if (endDate != null &&
                                                  endDate!.isBefore(
                                                    startDate!,
                                                  )) {
                                                endDate = null;
                                              }
                                            });
                                          }
                                        },
                                      ),
                                      // End date picker
                                      ListTile(
                                        leading: const Icon(
                                          Icons.calendar_today,
                                        ),
                                        title: Text(
                                          endDate == null
                                              ? "Select End Date"
                                              : "End: ${endDate!.toLocal().toString().split(' ')[0]}",
                                        ),
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            // If startDate is chosen, force endDate to be after it
                                            initialDate:
                                                startDate ?? DateTime.now(),
                                            firstDate:
                                                startDate ?? DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                          if (picked != null) {
                                            setState(() {
                                              endDate = picked;
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      // Button only enabled if both dates are selected
                                      onPressed:
                                          (startDate != null && endDate != null)
                                          ? () {
                                              // Calculate rental duration and total cost
                                              final days =
                                                  endDate!
                                                      .difference(startDate!)
                                                      .inDays +
                                                  1;
                                              final pricePerDay =
                                                  double.tryParse(apt.price) ??
                                                  0;
                                              final total = days * pricePerDay;

                                              Navigator.pop(context);
                                              // confirmation message
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    "Rented for $days days. Total: \$${total.toStringAsFixed(2)}",
                                                  ),
                                                ),
                                              );
                                            }
                                          : null,
                                      child: Text(
                                        (startDate != null && endDate != null)
                                            ? "Yes, Rent Now (\$${((endDate!.difference(startDate!).inDays + 1) * (double.tryParse(apt.price) ?? 0)).toStringAsFixed(2)})"
                                            : "Yes, Rent Now",
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 24,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.yellow[700],
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Rent Now!!",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              "\$${apt.price} / day",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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

//widget for features
Widget buildFeature(IconData icon, String label) {
  return Column(
    children: [
      Icon(icon, size: 28, color: Colors.blueGrey),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(fontSize: 14)),
    ],
  );
}

Widget buildStarRow(double rating) {
  int fullStars = rating.floor(); // whole star
  bool hasHalfStar = rating - fullStars >= 0.1; // check for half
  int emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

  List<Widget> stars = [];

  // full star
  for (int i = 0; i < fullStars; i++) {
    stars.add(Icon(Icons.star, color: getStarColor(rating), size: 24));
  }

  // half star
  if (hasHalfStar) {
    stars.add(Icon(Icons.star_half, color: getStarColor(rating), size: 24));
  }

  // empty star
  for (int i = 0; i < emptyStars; i++) {
    stars.add(const Icon(Icons.star_border, color: Colors.grey, size: 24));
  }

  return Row(children: stars);
}

Color getStarColor(double rating) {
  if (rating >= 5) return Colors.green;
  if (rating >= 4) return Colors.lime;
  if (rating >= 3) return Colors.yellow;
  if (rating >= 2) return Colors.orange;
  if (rating >= 0) return Colors.red;
  return Colors.grey;
}
