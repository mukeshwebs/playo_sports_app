import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/config/environment.dart';
import 'data/services/local_storage_service.dart';
import 'app.dart';

/// Application entry point
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set environment (can be changed based on build flavor)
  EnvironmentConfig.setEnvironment(Environment.development);

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize local storage
  final localStorage = LocalStorageService();
  await localStorage.init();

  // Run the app
  runApp(PlayoApp(localStorage: localStorage));
}
