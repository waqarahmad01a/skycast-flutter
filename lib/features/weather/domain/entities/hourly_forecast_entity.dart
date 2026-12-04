import 'package:equatable/equatable.dart';

class HourlyForecastEntity extends Equatable {
  final DateTime time;
  final int weatherCode;
  final double temperatureC;

  const HourlyForecastEntity({
    required this.time,
    required this.weatherCode,
    required this.temperatureC,
  });

  @override
  List<Object?> get props => [time, weatherCode, temperatureC];
}