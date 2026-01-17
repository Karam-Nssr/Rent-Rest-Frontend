import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class ApartmentInfo extends StatelessWidget {
  final String city;
  final int bedNum;
  final int bathNum;
  final int roomNum;
  final int size;
  final String description;
  final bool isAvailable;
  final double starsAvgRating;
  final bool isOwner;
  final String ownerNumber;

  const ApartmentInfo({
    Key? key,
    required this.city,
    required this.bedNum,
    required this.bathNum,
    required this.roomNum,
    required this.size,
    required this.description,
    required this.isAvailable,
    this.isOwner = false,
    required this.starsAvgRating,
    required this.ownerNumber,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 15),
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
          ),
          context,
        ),
        const SizedBox(height: 10),
        _buildCard(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildFeature(Icons.king_bed, "$bedNum ${'Beds'.tr()}"),
              _buildFeature(Icons.bathtub, "$bathNum ${'Baths'.tr()}"),
              _buildFeature(Icons.meeting_room, "$roomNum ${'Rooms'.tr()}"),
              _buildFeature(Icons.square_foot, "$size m²"),
            ],
          ),
          context,
        ),
        const SizedBox(height: 10),
        _buildCard(
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              description,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.left,
            ),
          ),
          context,
        ),
        const SizedBox(height: 10),
        _buildCard(
          Row(
            children: [
              const Icon(Icons.phone, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                'Owner Contact: $ownerNumber'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          context,
        ),
        const SizedBox(height: 10),
        _buildCard(
          Row(
            children: [
              Icon(
                isAvailable ? Icons.check_circle : Icons.cancel,
                color: isAvailable ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                '${'Status:'.tr()} ${isAvailable ? 'Available'.tr() : 'Booked'.tr()}',
                style: TextStyle(
                  fontSize: 16,
                  color: isAvailable ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          context,
        ),
        const SizedBox(height: 10),
        isOwner
            ? const SizedBox()
            : _buildCard(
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
                ),
                context,
              ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCard(Widget child, BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(12.0), child: child),
    );
  }

  Widget _buildFeature(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blueGrey),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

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

  Color _getStarColor(double rating) {
    if (rating >= 4) return Colors.green;
    if (rating >= 2.5) return Colors.orange;
    return Colors.red;
  }
}
