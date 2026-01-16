class Apartment {
  final String description;
  final String price;
  final String city;
  final String image;
  final int id;
  final double avgStars;
  Apartment({
    required this.description,
    required this.price,
    required this.city,
    required this.image,
    required this.id,
    required this.avgStars,
  });
  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      description: json['description'] ?? '',
      price: json['price']?.toString() ?? '',
      city: json['city'] ?? '',
      image: json['main_image']['path'] ?? '',
      id: json['id'] ?? 0,
      avgStars: (json['stars_avg_stars'] ?? 0).toDouble(),
    );
  }
}
