class DeliveryItem {
  const DeliveryItem({
    required this.id,
    required this.title,
    required this.status,
    required this.price,
    required this.pickupName,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffName,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.weightText,
    required this.distanceText,
    required this.iconName,
  });

  final int id;
  final String title;
  final String status;
  final double price;
  final String pickupName;
  final double pickupLat;
  final double pickupLng;
  final String dropoffName;
  final double dropoffLat;
  final double dropoffLng;
  final String weightText;
  final String distanceText;
  final String iconName;

  factory DeliveryItem.fromJson(Map<String, dynamic> json) {
    return DeliveryItem(
      id: json['id'] as int,
      title: json['title'] as String,
      status: json['status'] as String,
      price: (json['price'] as num).toDouble(),
      pickupName: json['pickup_name'] as String,
      pickupLat: (json['pickup_lat'] as num).toDouble(),
      pickupLng: (json['pickup_lng'] as num).toDouble(),
      dropoffName: json['dropoff_name'] as String,
      dropoffLat: (json['dropoff_lat'] as num).toDouble(),
      dropoffLng: (json['dropoff_lng'] as num).toDouble(),
      weightText: json['weight_text'] as String,
      distanceText: json['distance_text'] as String,
      iconName: json['icon_name'] as String,
    );
  }
}
