import '../../domain/entities/hourly_forecast_entity.dart';

class HourlyForecastModel extends HourlyForecastEntity {
  const HourlyForecastModel({
    required super.time,
    required super.weatherCode,
    required super.temperatureC,
  });

  static List<HourlyForecastModel> listFromOpenMeteoJson(
    Map<String, dynamic> json, {
    int maxItems = 24,
  }) {
    final hourly = json['hourly'] as Map<String, dynamic>?;
    if (hourly == null) return const [];

    final times = (hourly['time'] as List<dynamic>? ?? const []);
    final codes = (hourly['weather_code'] as List<dynamic>? ?? const []);
    final temps = (hourly['temperature_2m'] as List<dynamic>? ?? const []);

    final totalAvailable = [
      times.length,
      codes.length,
      temps.length,
    ].reduce((a, b) => a < b ? a : b);

    final now = DateTime.now();
    final items = <HourlyForecastModel>[];

    for (var i = 0; i < totalAvailable; i++) {
      final parsedTime = DateTime.tryParse(times[i].toString());
      if (parsedTime == null) continue;

      // Current and upcomming hours
      if (parsedTime.isBefore(now.subtract(const Duration(hours: 1)))) {
        continue;
      }

      items.add(
        HourlyForecastModel(
          time: parsedTime,
          weatherCode: (codes[i] as num).toInt(),
          temperatureC: (temps[i] as num).toDouble(),
        ),
      );

      if (items.length >= maxItems) break;
    }

    return items;
  }
}