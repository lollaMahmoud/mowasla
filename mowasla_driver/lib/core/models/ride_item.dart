class RideItem {
  const RideItem({
    required this.id,
    required this.pickupName,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationName,
    required this.destinationLat,
    required this.destinationLng,
    required this.tripType,
    required this.vehicleType,
    required this.paymentMethod,
    required this.estimatedFare,
    required this.distanceKm,
    required this.status,
    required this.riderName,
    required this.riderRating,
  });

  final int id;
  final String pickupName;
  final double pickupLat;
  final double pickupLng;
  final String destinationName;
  final double destinationLat;
  final double destinationLng;
  final String tripType;
  final String vehicleType;
  final String paymentMethod;
  final double estimatedFare;
  final double distanceKm;
  final String status;
  final String riderName;
  final double riderRating;

  factory RideItem.fromJson(Map<String, dynamic> json) {
    final ride = json['ride'] as Map<String, dynamic>;
    return RideItem(
      id: ride['id'] as int,
      pickupName: ride['pickup_name'] as String,
      pickupLat: (ride['pickup_lat'] as num).toDouble(),
      pickupLng: (ride['pickup_lng'] as num).toDouble(),
      destinationName: ride['destination_name'] as String,
      destinationLat: (ride['destination_lat'] as num).toDouble(),
      destinationLng: (ride['destination_lng'] as num).toDouble(),
      tripType: json['trip_type_label'] as String,
      vehicleType: ride['vehicle_type'] as String,
      paymentMethod: json['payment_method_label'] as String,
      estimatedFare: (ride['estimated_fare'] as num).toDouble(),
      distanceKm: (ride['distance_km'] as num).toDouble(),
      status: ride['status'] as String,
      riderName: json['rider_name'] as String,
      riderRating: (json['rider_rating'] as num).toDouble(),
    );
  }
}
