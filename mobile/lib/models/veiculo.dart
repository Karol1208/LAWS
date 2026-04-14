class Veiculo {
  final int id;
  final double lat;
  final double lng;

  Veiculo({required this.id, required this.lat, required this.lng});

  factory Veiculo.fromJson(Map<String, dynamic> json) {
    return Veiculo(
      id: json['id'],
      lat: json['lat'],
      lng: json['lng'],
    );
  }
}