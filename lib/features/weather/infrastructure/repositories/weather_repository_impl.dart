import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../domain/models/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../services/weather_api_service.dart';

// Implementación concreta del contrato WeatherRepository.
// Es el único lugar que sabe cómo obtener el clima realmente.
class WeatherRepositoryImpl implements WeatherRepository {
  
  // Recibe el servicio como dependencia, no lo crea él mismo
  final WeatherApiService apiService;

  WeatherRepositoryImpl({required this.apiService});

  // — Implementación 1: obtiene clima por GPS usando OpenWeatherMap —
  @override
  Future<Weather> getWeatherByLocation() async {

    // Verifica y solicita permisos de ubicación
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado');
    }

    // Obtiene las coordenadas GPS actuales
    final Position position = await Geolocator.getCurrentPosition();

    // Convierte las coordenadas en nombre de ciudad legible
    final List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    final String city = placemarks[0].locality ?? 'Ciudad desconocida';

    // Delega la llamada HTTP al servicio de infraestructura
    return apiService.fetchFromOpenWeather(
      position.latitude,
      position.longitude,
      city,
    );
  }

  // — Implementación 2: obtiene clima por coordenadas usando Open-Meteo —
  @override
  Future<Weather> getWeatherByCoordinates(double lat, double lon) async {

    // Convierte coordenadas a nombre de ciudad
    final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
    final String city = placemarks[0].locality ?? 'Ciudad desconocida';

    // Delega la llamada HTTP al servicio de Open-Meteo
    return apiService.fetchFromOpenMeteo(lat, lon, city);
  }
}