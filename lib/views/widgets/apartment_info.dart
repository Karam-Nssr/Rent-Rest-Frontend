import 'package:flutter/material.dart';

class ApartmentInfo extends StatelessWidget {
  final String city;
  final int bedNum;
  final int bathNum;
  final int roomNum;
  final int size;
  final String description;
  // final String ownerNumber;
  final bool isAvailable;
  final double starsAvgRating;
  final bool isOwner;

  const ApartmentInfo({
    Key? key,
    required this.city,
    required this.bedNum,
    required this.bathNum,
    required this.roomNum,
    required this.size,
    required this.description,
    // required this.ownerNumber,
    required this.isAvailable,
    this.isOwner = false,
    required this.starsAvgRating,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 15),

        // Location
        _buildCard(
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  city,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ), context,
        ),

        const SizedBox(height: 10),

        // Features
        _buildCard(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildFeature(Icons.king_bed, "$bedNum Beds"),
              _buildFeature(Icons.bathtub, "$bathNum Baths"),
              _buildFeature(Icons.meeting_room, "$roomNum Rooms"),
              _buildFeature(Icons.square_foot, "$size m²"),
            ],
          ), context,
        ),

        const SizedBox(height: 10),

        // Description
        _buildCard(
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              description,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.left,
            ),
          ), context,
        ),
        const SizedBox(height: 10),

        // Owner
        isOwner ? SizedBox() : _buildCard(
          Row(
            children: [
              const Icon(Icons.phone, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                "Owner Contact: ",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ), context,
        ),

        const SizedBox(height: 10),

        // Availability
        _buildCard(
          Row(
            children: [
              Icon(
                isAvailable ? Icons.check_circle : Icons.cancel,
                color: isAvailable ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                "Status: ${isAvailable ? "Available" : "Booked"}",
                style: TextStyle(
                  fontSize: 16,
                  color: isAvailable ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ), context,
        ),

        const SizedBox(height: 10),

        // Rating
        isOwner ? SizedBox() : _buildCard(
          Row(
            children: [
              _buildStarRow(starsAvgRating),
              const SizedBox(width: 8),
              Text(
                "$starsAvgRating / 5",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _getStarColor(starsAvgRating),
                ),
              ),
            ],
          ), context,
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // Helper: Card wrapper
  Widget _buildCard(Widget child, BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(12.0), child: child),
    );
  }

  // Helper: Feature item
  Widget _buildFeature(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blueGrey),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // Helper: Stars row
  Widget _buildStarRow(double rating) {
    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;

    return Row(
      children: List.generate(5, (index) {
        if (index < fullStars) {
          return const Icon(Icons.star, color: Colors.amber, size: 20);
        } else if (index == fullStars && halfStar) {
          return const Icon(Icons.star_half, color: Colors.amber, size: 20);
        } else {
          return const Icon(Icons.star_border, color: Colors.amber, size: 20);
        }
      }),
    );
  }

  // Helper: Star color
  Color _getStarColor(double rating) {
    if (rating >= 4) return Colors.green;
    if (rating >= 2.5) return Colors.orange;
    return Colors.red;
  }
}
