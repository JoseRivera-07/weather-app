import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'features/weather/presentation/screens/weather_screen.dart';

// Carga el archivo .env antes de iniciar la app
// async/await necesario porque leer el archivo toma un momento
Future<void> main() async {
  // Garantiza que Flutter esté listo antes de cargar el .env
  WidgetsFlutterBinding.ensureInitialized();

  // Carga las variables de entorno desde el archivo .env
  await dotenv.load(fileName: '.env');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Widget Clima',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      // Apunta a la nueva WeatherScreen de la capa de presentación
      home: const WeatherScreen(),
    );
  }
}