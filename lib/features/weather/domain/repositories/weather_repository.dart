import '../models/weather.dart';

// Contrato abstracto: definimos que puede hacer la app pero no especifica como 
//lo hace (Acuerdo entre Capas) 
abstract class WeatherRepository {


  Future<Weather> getWeatherByLocation();

  Future<Weather> getWeatherByCoordinates(double lat, double lon);
}
