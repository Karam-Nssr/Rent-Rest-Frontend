class Apartment {
  final String description;
  final int price;
  final String city;
 // final String image;

  Apartment({
    required this.description,
    required this.price,
    required this.city,
    //required this.image,
  });

  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      description: json['description'],
      price: json['price'],
      city: json['city'],
      //image: json['image'],
    );
  }
}