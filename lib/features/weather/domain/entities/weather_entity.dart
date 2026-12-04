import 'package:equatable/equatable.dart';

import 'daily_forecast_entity.dart';
import 'hourly_forecast_entity.dart';

class WeatherEntity extends Equatable {
  final String cityName;
  final double temperatureC;
  final double windSpeedKmh;
  final int weatherCode;
  final bool isDay;
  final List<DailyForecastEntity> dailyForecast;
  final List<HourlyForecastEntity> hourlyForecast;

  const WeatherEntity({
    required this.cityName,
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.isDay,
    this.dailyForecast = const [],
    this.hourlyForecast = const [],
  });

  @override
  List<Object?> get props => [
        cityName,
        temperatureC,
        windSpeedKmh,
        weatherCode,
        isDay,
        dailyForecast,
        hourlyForecast,
      ];
}