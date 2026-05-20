import '../models/weather.dart';
import '../repositories/weather_repository.dart';

// Usecase: representa UNA acción concreta que el usuario puede realizar.
// Su único trabajo es cooordinar entre la UI y el repositorio

class GetWeatherUsecase {
  // Recibe el repositorio como dependencia (no lo crea él mismo)
  final WeatherRepository repository;

  GetWeatherUsecase(this.repository);

  // Método principal. obtiene clima por GPS
  // La UI llama a esto sin saber nada de HTTP ni APIs
  Future<Weather> call() {
    return repository.getWeatherByLocation();
  }

  // Método secundario. obtiene clima por coordenadas (Open-Meteo)
  // Útil para comparar datos entre las dos APIs
  Future<Weather> callWithCoordinates(double lat, double lon) {
    return repository.getWeatherByCoordinates(lat, lon);
  }
}
