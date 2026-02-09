class Booking {
  final String id;
  final String busNumber;
  final String? busId;
  final String route;
  final String bookingDate;
  final int numberOfSeats;
  final double totalPrice;
  final String? qrCodeData;
  final String status;

  String get bookingId => id;

  Booking({
    required this.id,
    required this.busNumber,
    this.busId,
    required this.route,
    required this.bookingDate,
    required this.numberOfSeats,
    required this.totalPrice,
    this.status = 'CONFIRMED',
    this.qrCodeData,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'].toString(),
      busNumber: json['busNumber'] ?? '',
      busId: json['busId']?.toString(),
      route: json['route'] ?? '',
      bookingDate: json['bookingDate'] ?? '',
      numberOfSeats: json['numberOfSeats'] ?? 0,
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? 'CONFIRMED',
      qrCodeData: json['qrCodeData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'busNumber': busNumber,
      'busId': busId,
      'route': route,
      'bookingDate': bookingDate,
      'numberOfSeats': numberOfSeats,
      'totalPrice': totalPrice,
      'status': status,
      'qrCodeData': qrCodeData,
    };
  }
}