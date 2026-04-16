import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  final String osrmBaseUrl = 'https://router.project-osrm.org/route/v1/driving';

  Future<List<LatLng>> getRoute(LatLng start, LatLng destination, {String vehicleProfile = "Leve"}) async {
    final url = Uri.parse(
      '$osrmBaseUrl/${start.longitude},${start.latitude};${destination.longitude},${destination.latitude}?geometries=geojson',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;
          return coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();
        }
      }
    } catch (e) {
      print('Modo Offline (RF05): Calculando rota por Dog-Leg para perfil $vehicleProfile...');
      return _generateMockRoute(start, destination, vehicleProfile);
    }
    
    return _generateMockRoute(start, destination, vehicleProfile);
  }

  /// Verifica se o veículo desviou do trajeto original (RF03)
  /// Retorna true se a distância mínima para qualquer segmento da rota for maior que [thresholdMeters]
  bool isOffRoute(LatLng current, List<LatLng> route, {double thresholdMeters = 50.0}) {
    if (route.isEmpty) return false;
    
    double minDistance = double.infinity;
    
    for (int i = 0; i < route.length - 1; i++) {
      final d = _distanceToSegment(current, route[i], route[i+1]);
      if (d < minDistance) minDistance = d;
    }
    
    return minDistance > thresholdMeters;
  }

  double _distanceToSegment(LatLng p, LatLng a, LatLng b) {
    const Distance distance = Distance();
    
    // Simplificação para metros (Haversine base)
    final double l2 = math.pow(distance.as(LengthUnit.Meter, a, b), 2).toDouble();
    if (l2 == 0.0) return distance.as(LengthUnit.Meter, p, a);
    
    // Projeção escalar
    final double t = ((p.latitude - a.latitude) * (b.latitude - a.latitude) + 
                     (p.longitude - a.longitude) * (b.longitude - a.longitude)) / 
                     (math.pow(b.latitude - a.latitude, 2) + math.pow(b.longitude - a.longitude, 2));
    
    if (t < 0.0) return distance.as(LengthUnit.Meter, p, a);
    if (t > 1.0) return distance.as(LengthUnit.Meter, p, b);
    
    final LatLng projection = LatLng(
      a.latitude + t * (b.latitude - a.latitude),
      a.longitude + t * (b.longitude - a.longitude),
    );
    
    return distance.as(LengthUnit.Meter, p, projection);
  }

  List<LatLng> _generateMockRoute(LatLng start, LatLng end, String profile) {
    final midLng = start.longitude;
    final midLat = end.latitude;
    
    final points = <LatLng>[
      start,
      LatLng(start.latitude + (midLat - start.latitude) / 2, start.longitude + 0.005),
      LatLng(midLat, midLng),
      end
    ];
    return points;
  }
}
