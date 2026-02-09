class Parcel {
  final int? id;
  final String senderName;
  final String senderPhone;
  final String receiverName;
  final String receiverPhone;
  final String origin;
  final String destination;
  final double weight;
  final String parcelType;
  final String? status;
  final String? bookingDate;
  final double? price;
  final String? username;
  final String? trackingNumber;

  Parcel({
    this.id,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    required this.origin,
    required this.destination,
    required this.weight,
    required this.parcelType,
    this.status,
    this.bookingDate,
    this.price,
    this.username,
    this.trackingNumber,
  });

  factory Parcel.fromJson(Map<String, dynamic> json) {
    return Parcel(
      id: json['id'],
      senderName: json['senderName'],
      senderPhone: json['senderPhone'],
      receiverName: json['receiverName'],
      receiverPhone: json['receiverPhone'],
      origin: json['origin'],
      destination: json['destination'],
      weight: (json['weight'] as num).toDouble(),
      parcelType: json['parcelType'],
      status: json['status'],
      bookingDate: json['bookingDate'],
      price: (json['price'] as num?)?.toDouble(),
      username: json['username'],
      trackingNumber: json['trackingNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'senderName': senderName,
      'senderPhone': senderPhone,
      'receiverName': receiverName,
      'receiverPhone': receiverPhone,
      'origin': origin,
      'destination': destination,
      'weight': weight,
      'parcelType': parcelType,
      if (status != null) 'status': status,
      if (bookingDate != null) 'bookingDate': bookingDate,
      if (price != null) 'price': price,
      if (username != null) 'username': username,
      if (trackingNumber != null) 'trackingNumber': trackingNumber,
    };
  }
}
