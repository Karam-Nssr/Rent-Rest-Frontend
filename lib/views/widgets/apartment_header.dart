import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_bloc.dart';
import 'package:rent_rest/bloc/apartment/apartment_details_event.dart';

class ApartmentHeader extends StatefulWidget {
  final List<String> images;
  final bool isFavorite;
  final int apartmentId;
  final bool isOwner;

  const ApartmentHeader({
    Key? key,
    required this.images,
    required this.isFavorite,
    required this.apartmentId,
    this.isOwner = false,
  }) : super(key: key);

  @override
  State<ApartmentHeader> createState() => _ApartmentHeaderState();
}

class _ApartmentHeaderState extends State<ApartmentHeader> {
  final CarouselSliderController controller = CarouselSliderController();

  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              CarouselSlider(
                items: widget.images.map((path) {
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
                      _currentPage = index;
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
                      if (_currentPage > 0) {
                        _currentPage--;
                      } else {
                        _currentPage = widget.images.length - 1;
                      }
                      controller.animateToPage(
                        _currentPage,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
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
                      if (_currentPage < widget.images.length - 1) {
                        _currentPage++;
                      } else {
                        _currentPage = 0;
                      }
                      controller.animateToPage(
                        _currentPage,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    });
                  },
                ),
              ),

              // Favorite button
              widget.isOwner ? SizedBox() : Positioned(
                top: 6,
                right: 6,
                child: IconButton(
                  icon: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: widget.isFavorite ? Colors.red : Colors.black,
                      size: 28,
                    ),
                  ),
                  onPressed: () {
                    context.read<ApartmentDetailsBloc>().add(
                      ToggleFavorite(widget.apartmentId),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Scroll dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.images.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              width: _currentPage == index ? 12 : 8,
              height: _currentPage == index ? 12 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentPage == index ? Colors.blue : Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
