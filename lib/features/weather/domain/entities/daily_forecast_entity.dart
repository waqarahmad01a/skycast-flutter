import 'package:equatable/equatable.dart';

class DailyForecastEntity extends Equatable {
  final DateTime date;
  final int weatherCode;
  final double maxTempC;
  final double minTempC;

  const DailyForecastEntity({
    required this.date,
    required this.weatherCode,
    required this.maxTempC,
    required this.minTempC,
  });

  @override
  List<Object?> get props => [date, weatherCode, maxTempC, minTempC];
}