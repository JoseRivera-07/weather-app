class Weather {
  // Declaración de variables (tipo - nombre)
  final String city;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;
  final String icon;

  const Weather({

    // Este no se que hace me lo dió claude
    required this.city,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
  });
}
