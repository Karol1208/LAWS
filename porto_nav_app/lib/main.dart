import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'services/location_service.dart';
import 'services/routing_service.dart';
import 'services/realtime_sync_service.dart';
import 'services/assets_service.dart';
import 'services/ais_service.dart';
import 'screens/map_screen.dart';
import 'screens/login_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
// Service Locator
final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerSingleton<LocationService>(LocationService());
  getIt.registerSingleton<RoutingService>(RoutingService());
  getIt.registerSingleton<RealtimeSyncService>(RealtimeSyncService());
  getIt.registerSingleton<AssetsService>(AssetsService());
  getIt.registerSingleton<AisService>(AisService());
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Storage (Hive) for RNF03 & RF05
  await Hive.initFlutter();
  await Hive.openBox('interdictions_box');
  
  setupLocator();
  runApp(const PortoNavApp());
}

class PortoNavApp extends StatelessWidget {
  const PortoNavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Porto Nav MVP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
