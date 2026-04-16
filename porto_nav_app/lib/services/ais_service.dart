import 'dart:async';
import 'dart:math';

// Simula dados do protocolo AIS para identificar e rastrear navios
class AisShip {
  final String mmsi; 
  final String name;
  final double latitude;
  final double longitude;
  final double speedKnots;
  final double courseDegrees; // Direção
  final String status; // Em trânsito, Fundeado, Moored, etc.

  AisShip({
    required this.mmsi,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.speedKnots,
    required this.courseDegrees,
    required this.status,
  });

  AisShip copyWith({
    double? latitude,
    double? longitude,
    double? speedKnots,
    double? courseDegrees,
    String? status,
  }) {
    return AisShip(
      mmsi: mmsi,
      name: name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speedKnots: speedKnots ?? this.speedKnots,
      courseDegrees: courseDegrees ?? this.courseDegrees,
      status: status ?? this.status,
    );
  }
}

class AisService {
  final List<AisShip> _ships = [
    AisShip(
      mmsi: '710000001',
      name: 'VALE BRASIL',
      latitude: -2.5000,
      longitude: -44.3800,
      speedKnots: 11.2,
      courseDegrees: 185.0,
      status: 'Under way using engine'
    ),
    AisShip(
      mmsi: '710000002',
      name: 'STELLAR DAISY',
      latitude: -2.4800,
      longitude: -44.4000,
      speedKnots: 0.1,
      courseDegrees: 90.0,
      status: 'At anchor'
    ),
  ];

  final _aisStreamController = StreamController<List<AisShip>>.broadcast();

  Stream<List<AisShip>> get aisStream => _aisStreamController.stream;

  Timer? _simulationTimer;

  AisService() {
    _startSimulation();
  }

  void _startSimulation() {
    final random = Random();
    // A cada 3 segundos, atualizamos as posições dos navios simulando movimento realísticas AIS.
    _simulationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      for (int i = 0; i < _ships.length; i++) {
        var ship = _ships[i];
        if (ship.speedKnots > 0.5) {
          // Movimentar com base na velocidade e no curso
          // 1 knot = 1.852 km/h
          // Somando um delta na latitude/longitude para simular movimento na baía do porto
          
          double latDelta = -0.0002 * (ship.speedKnots / 10);
          double lngDelta = 0.0001 * (ship.speedKnots / 10);
          
          _ships[i] = ship.copyWith(
            latitude: ship.latitude + latDelta,
            longitude: ship.longitude + lngDelta,
          );
        }
      }
      _aisStreamController.add(List.unmodifiable(_ships));
    });
  }

  List<AisShip> getCurrentShips() => List.unmodifiable(_ships);

  void dispose() {
    _simulationTimer?.cancel();
    _aisStreamController.close();
  }
}
