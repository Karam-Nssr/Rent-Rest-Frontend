class ApartmentDetailsData {
  final int id;
  final String city;
  final String price;
  final String description;
  final int roomNum;
  final int bedNum;
  final int bathNum;
  final int size;
  final bool isFurnished;
  final bool isAvailable;
  final double? starsAvgStars;
  final double starsAvgRating;
  final List<String> images;
  final String ownerNumber;
  final String type;

  ApartmentDetailsData({
    required this.id,
    required this.city,
    required this.price,
    required this.description,
    required this.roomNum,
    required this.bedNum,
    required this.bathNum,
    required this.size,
    required this.isFurnished,
    required this.isAvailable,
    this.starsAvgStars,
    required this.starsAvgRating,
    required this.images,
    required this.type,
    required this.ownerNumber,
  });

  factory ApartmentDetailsData.fromJson(Map<String, dynamic> json) {
    List<String> images = [];
    if (json['media'] != null) {
      images = (json['media'] as List)
          .map((m) => (m as Map<String, dynamic>)['path'] as String)
          .toList();
    }

    return ApartmentDetailsData(
      id: json['id'] ?? 0,
      city: json['city'] ?? '',
      price: json['price'].toString(),
      description: json['description'] ?? '',
      roomNum: json['roomNum'] ?? 0,
      bedNum: json['bedNum'] ?? 0,
      bathNum: json['bathNum'] ?? 0,
      size: json['size'] ?? 0,
      isFurnished: json['is_furnished'] == 1,
      isAvailable: json['is_available'] == 1,

      starsAvgStars: json['stars_avg_stars'] != null
          ? (json['stars_avg_stars'] as num).toDouble()
          : null,

      starsAvgRating: json['stars_avg_stars'] != null
          ? (json['stars_avg_stars'] as num).toDouble()
          : 0.0,

      images: images,

      type: json['type'] ?? "apartment",
      ownerNumber: json['ownerNumber'] ?? "unAvailable",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city': city,
      'price': price,
      'description': description,
      'roomNum': roomNum,
      'bedNum': bedNum,
      'bathNum': bathNum,
      'size': size,
      'is_furnished': isFurnished ? 1 : 0,
      'is_available': isAvailable ? 1 : 0,
      'stars_avg_stars': starsAvgStars,
      'stars_avg_rating': starsAvgRating,
      'images': images,
      'type': type,
    };
  }

  @override
  String toString() {
    return '''
ApartmentDetailsData(
  id: $id,
  city: $city,
  price: $price,
  description: $description,
  roomNum: $roomNum,
  bedNum: $bedNum,
  bathNum: $bathNum,
  size: $size,
  isFurnished: $isFurnished,
  isAvailable: $isAvailable,
  starsAvgStars: $starsAvgStars,
  starsAvgRating: $starsAvgRating,
  images: $images,
  type: $type
)
''';
  }
}
