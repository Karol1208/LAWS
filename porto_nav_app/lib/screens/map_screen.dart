import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';

import '../services/location_service.dart';
import '../services/routing_service.dart';
import '../services/realtime_sync_service.dart';
import '../services/assets_service.dart';
import '../services/ais_service.dart';
import '../models/asset_location.dart';

class MapScreen extends StatefulWidget {
  final String role;
  const MapScreen({super.key, this.role = 'DRIVER'});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final _locationService = GetIt.I<LocationService>();
  final _routingService = GetIt.I<RoutingService>();
  final _syncService = GetIt.I<RealtimeSyncService>();
  final _assetsService = GetIt.I<AssetsService>();
  final _aisService = GetIt.I<AisService>();

  LatLng _currentPosition = const LatLng(-2.5550, -44.3750); // Initial Ponta da Madeira
  final LatLng _destination = const LatLng(-2.5650, -44.3650); // Minerio Patio

  List<LatLng> _routePoints = [];
  List<InterdictionEvent> _alerts = [];
  List<AisShip> _ships = [];
  StreamSubscription<Position>? _positionSub;
  StreamSubscription<InterdictionEvent>? _syncSub;
  StreamSubscription<List<AisShip>>? _aisSub;
  
  bool _isLoadingRoute = false;
  String? _cachePath;

  @override
  void initState() {
    super.initState();
    _prepareCache();
    _initServices();
  }

  void _prepareCache() async {
    final cacheDir = await getTemporaryDirectory();
    setState(() {
      _cachePath = "\${cacheDir.path}/map_cache";
    });
  }

  void _initServices() async {
    // 1. Pega posicao atual inicialmente
    final pos = await _locationService.getCurrentPosition();
    if (pos != null) {
      setState(() {
        _currentPosition = LatLng(pos.latitude, pos.longitude);
      });
      _mapController.move(_currentPosition, 15);
      _fetchRoute();
    } else {
      // Fallback
      _fetchRoute();
    }

    // 2. Ouve posicao dinamicamente (RF01 - Alta Precisão)
    _positionSub = _locationService.positionStream.listen((Position pos) {
      final newPos = LatLng(pos.latitude, pos.longitude);
      
      setState(() {
        _currentPosition = newPos;
      });

      // 2.1 RF03 - Recálculo Dinâmico (Re-routing)
      if (_routePoints.isNotEmpty && !_isLoadingRoute) {
        final offPath = _routingService.isOffRoute(newPos, _routePoints, thresholdMeters: 100);
        if (offPath) {
           print("VEÍCULO FORA DA ROTA! Recalculando...");
           _fetchRoute(); 
        }
      }
    });

    // 3. Ouve WebSockets por vias interditadas
    _syncSub = _syncService.interdictionStream.listen((event) {
      setState(() {
        _alerts.insert(0, event);
        if (_alerts.length > 3) _alerts.removeLast();
      });
      _fetchRoute(); // Recalcula rota obrigatoriamente
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Alerta Operacional: \${event.message}"),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 4),
        )
      );
    });

    // 4. Ouve Navios (AIS)
    _ships = _aisService.getCurrentShips();
    _aisSub = _aisService.aisStream.listen((ships) {
      if (mounted) {
        setState(() {
          _ships = ships;
        });
      }
    });
  }

  Future<void> _fetchRoute() async {
    setState(() => _isLoadingRoute = true);
    final route = await _routingService.getRoute(_currentPosition, _destination);
    setState(() {
      _routePoints = route;
      _isLoadingRoute = false;
    });
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _syncSub?.cancel();
    _aisSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsividade baseada no layout builder
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117), // Dark mode background
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Text('V', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("PORTO NAV", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("MVP PONTA DA MADEIRA", style: TextStyle(fontSize: 10, color: Colors.white54)),
              ],
            )
          ],
        ),
        actions: [
          if (_isLoadingRoute)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Recalcular Rota",
            onPressed: _fetchRoute,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800; // Desktop ou Tablet Landscape

          return Row(
            children: [
              // Alertas Layer (Sidebar no PC, omitido no Celular ou convertido em bottom sheet)
              if (isWide) _buildSidebar(),
              
              // Map Layer
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _currentPosition,
                        initialZoom: 14.0,
                        onLongPress: (tapPosition, point) {
                          _showGestaoMalhaDialog(point);
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.vale.portonav',
                          tileProvider: _cachePath != null 
                            ? CachedTileProvider(
                                store: HiveCacheStore(_cachePath!),
                              )
                            : null,
                        ),
                        PolylineLayer(
                          polylines: [
                            if (_routePoints.isNotEmpty)
                              Polyline(
                                points: _routePoints,
                                strokeWidth: 5.0,
                                color: Colors.blueAccent,
                              ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            ..._assetsService.getAssets().map((asset) {
                              final isPort = asset.categoria.toLowerCase().contains("porto") || asset.categoria.toLowerCase().contains("terminal");
                              return Marker(
                                width: 40.0,
                                height: 40.0,
                                point: LatLng(asset.latitude, asset.longitude),
                                child: Tooltip(
                                  message: "\${asset.nome}\n\${asset.categoria}",
                                  child: Icon(
                                    isPort ? Icons.directions_boat : Icons.terrain, 
                                    color: isPort ? Colors.lightBlueAccent : Colors.deepOrange, 
                                    size: 30
                                  ),
                                ),
                              );
                            }).toList(),
                            // Navios AIS
                            ..._ships.map((ship) {
                              return Marker(
                                width: 50.0,
                                height: 50.0,
                                point: LatLng(ship.latitude, ship.longitude),
                                child: Tooltip(
                                  message: "AIS: \${ship.name}\nVelocidade: \${ship.speedKnots} kts\nStatus: \${ship.status}",
                                  child: Icon(
                                    Icons.directions_boat_filled, 
                                    color: Colors.blueGrey, 
                                    size: 35
                                  ),
                                ),
                              );
                            }).toList(),
                            // Current Position Maker (Só pra Motorista)
                            if (widget.role != 'CCO')
                              Marker(
                                width: 40.0,
                                height: 40.0,
                                point: _currentPosition,
                                child: const Icon(Icons.local_shipping, color: Colors.amber, size: 30),
                              ),
                            Marker(
                              width: 40.0,
                              height: 40.0,
                              point: _destination,
                              child: const Icon(Icons.flag, color: Colors.green, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                    
                    Positioned(
                      bottom: 20,
                      right: 20,
                      child: FloatingActionButton(
                        backgroundColor: const Color(0xFF161B22),
                        onPressed: () {
                          _mapController.move(_currentPosition, 16);
                        },
                        child: const Icon(Icons.my_location, color: Colors.white),
                      ),
                    ),
                    if (widget.role == 'CCO') 
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("MODO CCO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      )

                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        height: 30,
        color: const Color(0xFF161B22),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("SISTEMA DE GESTÃO PORTUÁRIA", style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text("MODO OFFLINE: DESATIVADO", style: TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 300,
      color: const Color(0xFF161B22), // Surface cor
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.orange, size: 20),
                SizedBox(width: 8),
                Text("EVENTOS EM TEMPO REAL", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _alerts.isEmpty ? 1 : _alerts.length,
              itemBuilder: (context, index) {
                if (_alerts.isEmpty) {
                  return const Text("Nenhuma interdição reportada.", style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic));
                }
                final alert = _alerts[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    border: const Border(left: BorderSide(color: Colors.redAccent, width: 3)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Via Interditada", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(alert.operator, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(alert.message, style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showGestaoMalhaDialog(LatLng point) {
    if (widget.role != 'CCO') return; // Bloqueia edição de malha pra motoristas

    final nomeCtrl = TextEditingController();
    String categoria = 'Mineração';
    
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Gestão de Malha (CCO)'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Criar ativo ou emitir bloqueio em Lat: \${point.latitude.toStringAsFixed(4)}, Lng: \${point.longitude.toStringAsFixed(4)}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(labelText: 'Nome do Local / Motivo'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: categoria,
                      decoration: const InputDecoration(labelText: 'Tipo de Evento/Ativo'),
                      items: const [
                        DropdownMenuItem(value: 'Mineração', child: Text('Adicionar Mina')),
                        DropdownMenuItem(value: 'Terminal Portuário', child: Text('Adicionar Porto')),
                        DropdownMenuItem(value: 'Bloqueio', child: Text('Bloquear Via (Tempo Real)')),
                      ],
                      onChanged: (val) => setModalState(() => categoria = val!),
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                ElevatedButton(
                  onPressed: () {
                    if (nomeCtrl.text.isEmpty) return;
                    
                    if (categoria == 'Bloqueio') {
                      _syncService.addInterdiction('Alerta Manual: \${nomeCtrl.text}');
                    } else {
                      final novoAtivo = AssetLocation(
                        nome: nomeCtrl.text, 
                        categoria: categoria, 
                        latitude: point.latitude, 
                        longitude: point.longitude, 
                        cidade: 'Desconhecida', 
                        estado: '-', 
                        sistema: 'Custom'
                      );
                      _assetsService.addAsset(novoAtivo);
                      // Forca rebuild pra mostrar o marker
                      setState(() {});
                    }
                    Navigator.pop(ctx);
                  }, 
                  child: const Text('Salvar')
                )
              ],
            );
          }
        );
      }
    );
  }
}
