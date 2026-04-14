class Rota {
  final double lat;
  final double lng;

  Rota({required this.lat, required this.lng});

  factory Rota.fromJson(Map<String, dynamic> json) {
    return Rota(
      lat: json['lat'],
      lng: json['lng'],
    );
  }
}