import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';

class InterdictionEvent {
  final String message;
  final DateTime timestamp;
  final String operator; // RN03

  InterdictionEvent(this.message, this.timestamp, {this.operator = 'Sistema'});

  Map<String, dynamic> toJson() => {
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'operator': operator,
      };

  factory InterdictionEvent.fromJson(Map<String, dynamic> json) {
    return InterdictionEvent(
      json['message'] as String,
      DateTime.parse(json['timestamp'] as String),
      operator: json['operator'] as String? ?? 'Sistema',
    );
  }
}

class RealtimeSyncService {
  final _interdictionController = StreamController<InterdictionEvent>.broadcast();
  final _box = Hive.box('interdictions_box');

  Stream<InterdictionEvent> get interdictionStream => _interdictionController.stream;

  RealtimeSyncService() {
    _loadFromHive();
    _initMockConnection();
  }

  void _loadFromHive() {
    final data = _box.values.toList();
    for (var raw in data) {
      if (raw is Map) {
        // Casting keys to string if necessary, but Hive usually stores as provided
        final map = Map<String, dynamic>.from(raw);
        _interdictionController.add(InterdictionEvent.fromJson(map));
      }
    }
  }

  Future<void> _saveToHive(InterdictionEvent event) async {
    // Mantem apenas os ultimos 50 eventos para economia de espaço (RF05/RNF03)
    if (_box.length > 50) {
      await _box.deleteAt(0);
    }
    await _box.add(event.toJson());
  }

  /// Simula uma conexão WebSocket/MQTT constante (RF07)
  void _initMockConnection() {
    Timer.periodic(const Duration(minutes: 5), (timer) {
      addInterdiction('Alerta: Via interditada no pátio ferroviário.');
    });
  }

  /// Permite que o Gestor CCO adicione uma interdição manualmente e Sincroniza Offline (RN01 / RN03)
  void addInterdiction(String message, {String operator = 'Operador CCO'}) {
    final evento = InterdictionEvent(message, DateTime.now(), operator: operator);
    _saveToHive(evento);
    _interdictionController.add(evento);
  }

  void dispose() {
    _interdictionController.close();
  }
}
