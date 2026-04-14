import 'package:flutter/material.dart';
import 'mapa_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _metricCard({
    required IconData icon,
    required String title,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0D2344),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF254D80)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: accent.withOpacity(0.15),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, color: Color(0xFFB8CCE8)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventTile(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1C36),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF21446F)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartPort Dashboard'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: Text('Porto Ponta da Madeira')),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _metricCard(
                icon: Icons.local_shipping,
                title: 'Veículos Ativos',
                value: '12',
                accent: const Color(0xFFFFC44D),
              ),
              const SizedBox(height: 10),
              _metricCard(
                icon: Icons.route,
                title: 'Rotas em Execução',
                value: '8',
                accent: const Color(0xFF5AB2FF),
              ),
              const SizedBox(height: 10),
              _metricCard(
                icon: Icons.warning_amber_rounded,
                title: 'Bloqueios Atuais',
                value: '3',
                accent: const Color(0xFFFF5D67),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D2344),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF254D80)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alertas Recentes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _eventTile('Bloqueio: Via X interditada há 2 min', const Color(0xFFFF5D67)),
                      _eventTile('Congestionamento na Área Y há 5 min', const Color(0xFFFFC44D)),
                      _eventTile('Desvio recomendado: Rota Z há 8 min', const Color(0xFF4AC4FF)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.map),
                  label: const Text('Abrir Mapa Operacional'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F7BFF),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapaScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
