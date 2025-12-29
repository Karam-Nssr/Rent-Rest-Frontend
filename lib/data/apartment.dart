class Apartment {
  final String description;
  final String price;
  final String city;
  final String image;
  final int id;
  Apartment({
    required this.description,
    required this.price,
    required this.city,
    required this.image,
    required this.id,
  });
  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      description: json['description'] ?? '',
      price: json['price']?.toString() ?? '',
      city: json['city'] ?? '',
      image: json['main_image']['path'] ?? '',
      id: json['id'] ?? 0,
    );
  }
}
