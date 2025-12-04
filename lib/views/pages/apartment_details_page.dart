import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../data/apartment.dart';

class ApartmentDetailPage extends StatefulWidget {
  final Apartment apt;

  const ApartmentDetailPage({super.key, required this.apt});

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
    return Scaffold(
      appBar: AppBar(title: Text(widget.apt.description)),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

          Stack(
          children: [
            Image.network(
              "https://apartment-reservations-application.onrender.com/storage/"+widget.apt.image,
              //"https://apartment-reservations-application.onrender.com/storage/apartments/fr1HSurf12EEwsbzWlCYsKynATS6kn8xXDcPAdak.jpg",
              width: double.infinity,
              height: 320,
              fit: BoxFit.fill,
            ),
            /*CarouselSlider(
          items: widget.apt.imageUrls.map((path) {
      return Image.asset(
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
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
    );
    } else {
    currentPage = widget.apt.imageUrls.length - 1;
    controller.animateToPage(
    currentPage,
    duration: const Duration(milliseconds: 300),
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
    if (currentPage < widget.apt.imageUrls.length - 1) {
    currentPage++;
    controller.animateToPage(
    currentPage,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
    );
    } else {
    currentPage = 0;
    controller.animateToPage(
    currentPage,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
    );
    }
    });
    },
    ),
    ),*/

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
    isFavorite ? Icons.favorite : Icons.favorite_border,
    color: isFavorite ? Colors.red : Colors.black,
    size: 28,
    ),
    ),
    onPressed: () {
    setState(() {
    isFavorite = !isFavorite;
    });
    },
    ),
    ),
    ],
    ),

    //scroll dots
    /*Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(
    widget.apt.imageUrls.length,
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
    color: currentPage == index ? Colors.blue : Colors.grey,
    ),
    ),
    ),
    ),*/

    const SizedBox(height: 20),

    //Title
    Text(
    widget.apt.description,
    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    ),

    const SizedBox(height: 10),

    // 💰 Rent
    Text(
    "\$${widget.apt.price} / month",
    style: const TextStyle(fontSize: 20, color: Colors.green),
    ),

    const SizedBox(height: 10),


    // 📍 Location
    Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Row(
    children: [
    const Icon(Icons.location_on, color: Colors.red),
    const SizedBox(width: 8),
    Expanded(
    child: Text(
    widget.apt.city,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
    //buildFeature(Icons.bed, "${widget.apt.bedNum} Beds"),
      buildFeature(Icons.bed, "3 Beds"),
    //buildFeature(Icons.bathtub, "${widget.apt.bathroomNum} Baths"),
      buildFeature(Icons.bathtub, "2 Baths"),
    //buildFeature(Icons.meeting_room, "${widget.apt.roomNum} Rooms"),
      buildFeature(Icons.meeting_room, "4 Rooms"),
      //buildFeature(Icons.square_foot, "${widget.apt.size} m²"),
      buildFeature(Icons.square_foot, "140 m²"),

    ],
    ),
    ),
    ),

    const SizedBox(height: 20),

    //Description
    Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Text(
    widget.apt.description,
    style: const TextStyle(fontSize: 18),
    ),
    ),
    ),

    const SizedBox(height: 20),

    //Owner
    Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Row(
    children: [
    const Icon(Icons.phone, color: Colors.blue),
    const SizedBox(width: 8),
    Text(
    //"Owner Contact: ${widget.apt.ownerNumber}",
      "Owner Contact: 0943224526",
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    ),
    ],
    ),
    ),
    ),


    const SizedBox(height: 10),

    //Availability
    Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Row(
    children: [
    /*Icon(
    widget.apt.availability.toLowerCase() == "available"
    ? Icons.check_circle
        : Icons.cancel,
    color: widget.apt.availability.toLowerCase() == "available"
    ? Colors.green
        : Colors.red,
    ),*/
      Icon(Icons.check_circle),
    const SizedBox(width: 8),
    Text(
    //"Availability: ${widget.apt.availability}",
      "Availability: Available",
      style: TextStyle(
    fontSize: 16,
    /*color: widget.apt.availability.toLowerCase() == "available"
    ? Colors.green
        : Colors.red,*/
        color: Colors.green,
    fontWeight: FontWeight.w600,
    ),
    ),
    ],
    ),
    ),
    ),

    const SizedBox(height: 10),


                //Quality
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        //Stars
                        //buildStarRow(widget.apt.starRating),
                        buildStarRow(4.5),
                        const SizedBox(width: 8),
                        Text(
                          //"${widget.apt.starRating} / 5",
                          "4.5 / 5",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            //color: getStarColor(widget.apt.starRating),
                            color: getStarColor(4.5),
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
    );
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
    int fullStars = rating.floor(); // whole stars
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
}

