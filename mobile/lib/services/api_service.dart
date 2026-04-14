import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/veiculo.dart';
import '../models/rota.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8000";
  static const Duration _timeout = Duration(seconds: 6);

  static final List<Map<String, dynamic>> _mockVeiculos = [
    {"id": "05", "lat": -10.1843, "lng": -48.3334, "status": "Em Trânsito"},
    {"id": "07", "lat": -10.1836, "lng": -48.3325, "status": "Em Rota"},
    {"id": "12", "lat": -10.1828, "lng": -48.3342, "status": "Disponível"},
  ];

  static final List<Map<String, dynamic>> _mockRota = [
    {"lat": -10.1844, "lng": -48.3346},
    {"lat": -10.1838, "lng": -48.3340},
    {"lat": -10.1834, "lng": -48.3330},
    {"lat": -10.1829, "lng": -48.3322},
  ];

  static final List<Map<String, dynamic>> _mockEventos = [
    {"tipo": "Bloqueio", "mensagem": "Via X interditada há 2 min", "severidade": "alta"},
    {"tipo": "Congestionamento", "mensagem": "Área Y com tráfego elevado", "severidade": "media"},
    {"tipo": "Desvio", "mensagem": "Desvio recomendado: Rota Z", "severidade": "baixa"},
  ];

  static Future<List<Veiculo>> getVeiculos() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/veiculos")).timeout(_timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = json.decode(res.body);
        if (data is List) {
          return data.map<Veiculo>((v) => Veiculo.fromJson(v)).toList();
        }
      }
    } catch (_) {}
    return _mockVeiculos.map((v) => Veiculo.fromJson(v)).toList();
  }

  static Future<List<Rota>> getRota() async {
    try {
      final res = await http
          .get(Uri.parse(
          "$baseUrl/rota?orig_lat=-10.184&orig_lng=-48.333&dest_lat=-10.186&dest_lng=-48.335"))
          .timeout(_timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = json.decode(res.body);
        if (data is List) {
          return data.map<Rota>((r) => Rota.fromJson(r)).toList();
        }
      }
    } catch (_) {}
    return _mockRota.map((r) => Rota.fromJson(r)).toList();
  }

  static Future<List<Map<String, dynamic>>> getEventos() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/eventos")).timeout(_timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = json.decode(res.body);
        if (data is List) {
          return data.cast<Map<String, dynamic>>();
        }
      }
    } catch (_) {}
    return _mockEventos;
  }

  static Future<bool> criarBloqueio(double lat, double lng) async {
    try {
      final uri = Uri.parse("$baseUrl/bloqueio?lat=$lat&lng=$lng");
      final res = await http.post(uri).timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
