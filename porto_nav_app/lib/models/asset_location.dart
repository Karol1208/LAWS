class AssetLocation {
  final String nome;
  final String categoria;
  final String? mineral;
  final double latitude;
  final double longitude;
  final String cidade;
  final String estado;
  final String sistema;

  AssetLocation({
    required this.nome,
    required this.categoria,
    this.mineral,
    required this.latitude,
    required this.longitude,
    required this.cidade,
    required this.estado,
    required this.sistema,
  });

  factory AssetLocation.fromJson(Map<String, dynamic> json) {
    return AssetLocation(
      nome: json['nome'],
      categoria: json['categoria'],
      mineral: json['mineral'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      cidade: json['cidade'],
      estado: json['estado'],
      sistema: json['sistema'],
    );
  }
}
