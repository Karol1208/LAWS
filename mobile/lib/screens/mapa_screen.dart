import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/veiculo.dart';
import '../models/rota.dart';
import '../services/api_service.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  List<Veiculo> veiculos = [];
  List<Rota> rota = [];
  List<Map<String, dynamic>> eventos = [];
  Timer? timer;
  String trafegoAtual = "Moderado";

  @override
  void initState() {
    super.initState();
    carregarDados();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => carregarDados());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> carregarDados() async {
    try {
      final v = await ApiService.getVeiculos();
      final r = await ApiService.getRota();
      final e = await ApiService.getEventos();

      setState(() {
        veiculos = v;
        rota = r;
        eventos = e;
        final bloqueiosEstimados = e.where((ev) => (ev["tipo"] ?? "").toString().toLowerCase().contains("bloq")).length;
        trafegoAtual = bloqueiosEstimados >= 2 ? "Alto" : bloqueiosEstimados == 1 ? "Moderado" : "Baixo";
      });
    } catch (_) {
      // mantém último estado na falha
    }
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains("manut")) return const Color(0xFFFF5D67);
    if (s.contains("disp")) return const Color(0xFF35D17F);
    return const Color(0xFFFFC44D);
  }

  @override
  Widget build(BuildContext context) {
    final center = veiculos.isNotEmpty
        ? LatLng(veiculos.first.lat, veiculos.first.lng)
        : const LatLng(-10.184, -48.333);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mapa Operacional"),
        actions: [
          IconButton(
            onPressed: carregarDados,
            icon: const Icon(Icons.refresh),
            tooltip: "Atualizar",
          )
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 14.8,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              ),
              if (rota.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: rota.map((p) => LatLng(p.lat, p.lng)).toList(),
                      strokeWidth: 5,
                      color: const Color(0xFFFFD249),
                    )
                  ],
                ),
              MarkerLayer(
                markers: veiculos.map((v) {
                  return Marker(
                    point: LatLng(v.lat, v.lng),
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _statusColor(v.status),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 10,
                            color: Colors.black45,
                          )
                        ],
                      ),
                      child: const Icon(Icons.local_shipping, color: Colors.white, size: 22),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xCC0A1B33),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF295A94)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Veículos: ${veiculos.length}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("Rota ativa: ${rota.length > 1 ? "Sim" : "Não"}"),
                  Text("Tráfego: $trafegoAtual"),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xD10A1B33),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF295A94)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Eventos Recentes",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (eventos.isEmpty)
                    const Text("Sem eventos no momento.")
                  else
                    ...eventos.take(3).map(
                          (ev) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text("• ${ev["tipo"]}: ${ev["mensagem"]}"),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
