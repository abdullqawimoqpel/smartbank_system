class Agent {
  final String id;
  final String name;
  final String arabicName;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String workingHours;
  final bool isOpenNow;
  final double distance;

  Agent({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.workingHours,
    required this.isOpenNow,
    required this.distance,
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['id'],
      name: json['name'],
      arabicName: json['arabicName'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      phone: json['phone'],
      workingHours: json['workingHours'],
      isOpenNow: json['isOpenNow'],
      distance: json['distance'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'arabicName': arabicName,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone,
    'workingHours': workingHours,
    'isOpenNow': isOpenNow,
    'distance': distance,
  };
}
