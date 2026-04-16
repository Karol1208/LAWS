import 'package:flutter/material.dart';
import 'map_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _selectedProfile = 'Leve (Camionetes)';

  void _loginAs(BuildContext context, String role) {
    // Aqui poderiamos passar o perfil do veiculo
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MapScreen(role: role)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.anchor, size: 60, color: Colors.blueAccent),
              const SizedBox(height: 16),
              const Text(
                "PORTO NAV",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                "Sistema de Gestão e Roteamento",
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.dashboard),
                  label: const Text("Entrar como CCO (Painel)"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _loginAs(context, 'CCO'),
                ),
              ),
              const SizedBox(height: 24),
              const Text("OU", style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 24),
              // Pefil do Veículo
              DropdownButtonFormField<String>(
                value: _selectedProfile,
                decoration: const InputDecoration(
                  labelText: 'Perfil do Veículo Movel',
                  labelStyle: TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(),
                ),
                dropdownColor: const Color(0xFF161B22),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'Leve (Camionetes)', child: Text('Leve (Camionetes)')),
                  DropdownMenuItem(value: 'Pesado (Carga Viva/Minério)', child: Text('Pesado (Carga Viva/Minério)')),
                  DropdownMenuItem(value: 'Equipamento Especial', child: Text('Equipamento Especial')),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedProfile = val!;
                  });
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.local_shipping),
                  label: const Text("Entrar como Motorista"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.amber.shade800,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _loginAs(context, 'DRIVER_\${_selectedProfile}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

