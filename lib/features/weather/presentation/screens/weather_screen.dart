import 'package:flutter/material.dart';
import '../../domain/models/weather.dart';
import '../../domain/usecases/get_weather_usecase.dart';
import '../../infrastructure/repositories/weather_repository_impl.dart';
import '../../infrastructure/services/weather_api_service.dart';

// Capa de presentación: solo muestra datos, no sabe nada de HTTP ni APIs.
// Usa FutureBuilder para manejar los 3 estados: cargando, error y datos.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  
  // — Ensamblaje de las capas (Dependency Injection manual) —
  // La UI no sabe qué API se usa, solo conoce el UseCase
  final GetWeatherUseCase _getWeatherUseCase = GetWeatherUseCase(
    WeatherRepositoryImpl(
      apiService: WeatherApiService(),
    ),
  );

  // Futuros que representan las dos fuentes de datos simultáneas
  late Future<Weather> _openWeatherFuture;
  late Future<Weather> _openMeteoFuture;

  @override
  void initState() {
    super.initState();
    // Dispara ambas peticiones al mismo tiempo al iniciar la pantalla
    _loadWeather();
  }

  void _loadWeather() {
    // OpenWeatherMap: usa GPS automáticamente
    _openWeatherFuture = _getWeatherUseCase.call();

    // Open-Meteo: usamos coordenadas de Bogotá como ejemplo
    // En una app real se pasarían las coordenadas del GPS
    _openMeteoFuture = _getWeatherUseCase.callWithCoordinates(4.6097, -74.0817);

    // Refresca la UI para que FutureBuilder use los nuevos futuros
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // — Fondo degradado azul oscuro —
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // — Título de la pantalla —
                const Text(
                  '🌤 Widget Clima',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Dos fuentes de datos en tiempo real',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
                const SizedBox(height: 32),

                // — Tarjeta OpenWeatherMap —
                const Text(
                  'OpenWeatherMap (GPS)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // FutureBuilder maneja automáticamente loading/error/datos
                FutureBuilder<Weather>(
                  future: _openWeatherFuture,
                  builder: (context, snapshot) {
                    return _buildWeatherCard(snapshot, Colors.blue.shade900);
                  },
                ),

                const SizedBox(height: 32),

                // — Tarjeta Open-Meteo —
                const Text(
                  'Open-Meteo (Coordenadas)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                FutureBuilder<Weather>(
                  future: _openMeteoFuture,
                  builder: (context, snapshot) {
                    return _buildWeatherCard(snapshot, Colors.teal.shade900);
                  },
                ),

                const SizedBox(height: 32),

                // — Botón de actualizar —
                Center(
                  child: ElevatedButton.icon(
                    onPressed: _loadWeather,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // — Widget reutilizable para mostrar una tarjeta de clima —
  // Recibe el snapshot de FutureBuilder y el color de fondo
  Widget _buildWeatherCard(AsyncSnapshot<Weather> snapshot, Color color) {

    // Estado 1: cargando
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _card(
        color,
        const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    // Estado 2: error
    if (snapshot.hasError) {
      return _card(
        color,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Error: ${snapshot.error}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    // Estado 3: datos listos
    final weather = snapshot.data!;
    return _card(
      color,
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Ciudad e ícono
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  weather.city,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Image.network(
                  'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                  width: 60,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.cloud, color: Colors.white, size: 40),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Temperatura grande
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w200,
                color: Colors.white,
              ),
            ),

            // Descripción
            Text(
              weather.description.toUpperCase(),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),

            // Humedad y viento
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _infoChip('💧 Humedad', '${weather.humidity}%'),
                _infoChip('💨 Viento', '${weather.windSpeed} m/s'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // — Contenedor con bordes redondeados para cada tarjeta —
  Widget _card(Color color, Widget child) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: child,
    );
  }

  // — Chip pequeño para mostrar humedad y viento —
  Widget _infoChip(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}