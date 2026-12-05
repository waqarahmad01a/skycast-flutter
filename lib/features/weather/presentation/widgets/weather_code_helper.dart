import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WeatherCodeInfo {
  final String label;
  final IconData icon;
  final Color accentColor;

  const WeatherCodeInfo({
    required this.label,
    required this.icon,
    required this.accentColor,
  });
}

WeatherCodeInfo mapWeatherCode(int code, {bool isDay = true}) {
  if (code == 0) {
    return WeatherCodeInfo(
      label: 'Clear Sky',
      icon: isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
      accentColor: isDay ? AppColors.sunAmber : AppColors.moonCyan,
    );
  }
  if (code == 1 || code == 2) {
    return WeatherCodeInfo(
      label: 'Partly Cloudy',
      icon: isDay ? Icons.cloud_queue_rounded : Icons.nights_stay_rounded,
      accentColor: isDay
          ? AppColors.partlyCloudyDay
          : AppColors.partlyCloudyNight,
    );
  }
  if (code == 3) {
    return const WeatherCodeInfo(
      label: 'Overcast',
      icon: Icons.cloud_rounded,
      accentColor: AppColors.overcastSilver,
    );
  }
  if (code == 45 || code == 48) {
    return const WeatherCodeInfo(
      label: 'Foggy',
      icon: Icons.foggy,
      accentColor: AppColors.fogSlate,
    );
  }
  if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
    return const WeatherCodeInfo(
      label: 'Rain',
      icon: Icons.grain_rounded,
      accentColor: AppColors.rainCyan,
    );
  }
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return const WeatherCodeInfo(
      label: 'Snow',
      icon: Icons.ac_unit_rounded,
      accentColor: AppColors.snowFrost,
    );
  }
  if (code >= 95) {
    return const WeatherCodeInfo(
      label: 'Thunderstorm',
      icon: Icons.thunderstorm_rounded,
      accentColor: AppColors.stormPink,
    );
  }
  return const WeatherCodeInfo(
    label: 'Unknown',
    icon: Icons.help_outline_rounded,
    accentColor: AppColors.fogSlate,
  );
}