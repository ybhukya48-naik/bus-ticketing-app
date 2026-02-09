class Bus {
  final String id;
  final String busNumber;
  final String route;
  final int capacity;
  final int availableSeats;
  final String currentLocation;
  final double? latitude;
  final double? longitude;
  final double rating;
  final String price;
  final String busType;
  final String? routeStopsOrder;
  final List<String> amenities;
  final int healthScore;
  final int delayProbability;
  final String crowdLevel;

  Bus({
    required this.id,
    required this.busNumber,
    required this.route,
    required this.capacity,
    required this.availableSeats,
    required this.currentLocation,
    this.latitude,
    this.longitude,
    required this.rating,
    required this.price,
    this.busType = 'Standard AC',
    this.routeStopsOrder,
    this.amenities = const ['WiFi', 'AC', 'Charging'],
    this.healthScore = 90,
    this.delayProbability = 10,
    this.crowdLevel = 'LOW',
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    // Robust price parsing
    String priceStr = '0';
    if (json['price'] != null) {
      if (json['price'] is num) {
        priceStr = json['price'].toDouble().toString();
      } else {
        priceStr = json['price'].toString();
      }
    }

    return Bus(
      id: json['id'].toString(),
      busNumber: json['busNumber'] ?? '',
      route: json['route'] ?? '',
      capacity: json['capacity'] ?? 0,
      availableSeats: json['availableSeats'] ?? 0,
      currentLocation: json['currentLocation'] ?? '',
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      rating: (json['rating'] ?? 0.0).toDouble(),
      price: priceStr,
      busType: json['busType'] ?? 'Standard AC',
      routeStopsOrder: json['routeStopsOrder'],
      amenities: json['amenities'] != null 
          ? List<String>.from(json['amenities']) 
          : ['WiFi', 'AC', 'Charging'],
      healthScore: json['healthScore'] ?? 90,
      delayProbability: json['delayProbability'] ?? 10,
      crowdLevel: json['crowdLevel'] ?? 'LOW',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'busNumber': busNumber,
      'route': route,
      'capacity': capacity,
      'availableSeats': availableSeats,
      'currentLocation': currentLocation,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'price': double.parse(price),
      'busType': busType,
      'routeStopsOrder': routeStopsOrder,
      'amenities': amenities,
      'healthScore': healthScore,
      'delayProbability': delayProbability,
      'crowdLevel': crowdLevel,
    };
  }
}
