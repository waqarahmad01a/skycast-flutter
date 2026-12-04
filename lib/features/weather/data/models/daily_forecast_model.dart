import '../../domain/entities/daily_forecast_entity.dart';

class DailyForecastModel extends DailyForecastEntity {
  const DailyForecastModel({
    required super.date,
    required super.weatherCode,
    required super.maxTempC,
    required super.minTempC,
  });

  static List<DailyForecastModel> listFromOpenMeteoJson(
    Map<String, dynamic> json,
  ) {
    final daily = json['daily'] as Map<String, dynamic>?;
    if (daily == null) return const [];

    final times = (daily['time'] as List<dynamic>? ?? const []);
    final codes = (daily['weather_code'] as List<dynamic>? ?? const []);
    final maxTemps =
        (daily['temperature_2m_max'] as List<dynamic>? ?? const []);
    final minTemps =
        (daily['temperature_2m_min'] as List<dynamic>? ?? const []);

    final count = [
      times.length,
      codes.length,
      maxTemps.length,
      minTemps.length,
    ].reduce((a, b) => a < b ? a : b);

    final items = <DailyForecastModel>[];
    for (var i = 0; i < count; i++) {
      final parsedDate = DateTime.tryParse(times[i].toString());
      if (parsedDate == null) continue;

      items.add(
        DailyForecastModel(
          date: parsedDate,
          weatherCode: (codes[i] as num).toInt(),
          maxTempC: (maxTemps[i] as num).toDouble(),
          minTempC: (minTemps[i] as num).toDouble(),
        ),
      );
    }

    return items;
  }
}