class Booking {
  final int id;
  final int apartmentId;
  final String startDate;
  final String endDate;
  final String status;
  final double price;

  Booking({
    required this.id,
    required this.apartmentId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.price,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      apartmentId: json['apartment_id'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      status: json['status'],
      price: (json['price'] as num).toDouble(),
    );
  }
}
