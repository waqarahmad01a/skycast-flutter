import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/daily_forecast_entity.dart';
import '../../domain/entities/hourly_forecast_entity.dart';
import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../widgets/weather_code_helper.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  int _selectedDayIndex = 0;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    setState(() => _selectedDayIndex = 0);
    context.read<WeatherCubit>().fetchWeather(_cityController.text);
  }

  String _weekdayLabel(DateTime date) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[date.weekday - 1];
  }

  String _hourLabel(DateTime time) {
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour12:00 $period';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<HourlyForecastEntity> _hoursForSelectedDay(
    List<HourlyForecastEntity> allHours,
    DateTime selectedDate,
  ) {
    final now = DateTime.now();
    final isToday = _isSameDay(selectedDate, now);

    return allHours.where((item) {
      if (!_isSameDay(item.time, selectedDate)) return false;
      if (isToday) {
        return !item.time.isBefore(now.subtract(const Duration(hours: 1)));
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.wb_twilight_rounded, color: AppColors.skyAccent),
            SizedBox(width: 8),
            Text(
              'SkyCast',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.4),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.bgDarkNavy,
              AppColors.bgMidnightBlue,
              AppColors.bgRoyalBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cityController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        decoration: InputDecoration(
                          hintText: 'Search city (Islamabad, Tokyo, London)',
                          hintStyle: const TextStyle(color: AppColors.textMuted),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor:
                              AppColors.surfaceWhite.withOpacity(0.10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _search,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.skyAccent,
                        foregroundColor: AppColors.bgDarkNavy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Search',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: BlocBuilder<WeatherCubit, WeatherState>(
                    builder: (context, state) {
                      if (state is WeatherInitial) {
                        return const Center(
                          child: Text(
                            'Search a city to explore live weather & forecasts.',
                            style: TextStyle(color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      if (state is WeatherLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.skyAccent,
                          ),
                        );
                      }
                      if (state is WeatherError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.message,
                                style: const TextStyle(
                                  color: AppColors.errorSoftRed,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: _search,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textPrimary,
                                  side: const BorderSide(
                                    color: AppColors.textSubtleBorder,
                                  ),
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }
                      if (state is WeatherLoaded) {
                        final w = state.weather;
                        final currentInfo = mapWeatherCode(
                          w.weatherCode,
                          isDay: w.isDay,
                        );

                        final safeIndex = w.dailyForecast.isEmpty
                            ? 0
                            : _selectedDayIndex.clamp(
                                0,
                                w.dailyForecast.length - 1,
                              );
                        final DailyForecastEntity? selectedDay =
                            w.dailyForecast.isEmpty
                                ? null
                                : w.dailyForecast[safeIndex];
                        final hoursToShow = selectedDay == null
                            ? w.hourlyForecast
                            : _hoursForSelectedDay(
                                w.hourlyForecast,
                                selectedDay.date,
                              );

                        final selectedDayLabel = selectedDay == null
                            ? 'Hourly Forecast'
                            : _isSameDay(selectedDay.date, DateTime.now())
                                ? 'Today Hourly Forecast'
                                : '${_weekdayLabel(selectedDay.date)} Hourly Forecast';

                        return ListView(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.surfaceWhite.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color:
                                      AppColors.surfaceWhite.withOpacity(0.18),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    w.cityName,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: currentInfo.accentColor
                                          .withOpacity(0.18),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      currentInfo.icon,
                                      size: 46,
                                      color: currentInfo.accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    currentInfo.label,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${w.temperatureC.toStringAsFixed(1)} °C',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 44,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Wind: ${w.windSpeedKmh.toStringAsFixed(1)} km/h',
                                    style: const TextStyle(
                                      color: AppColors.iceBlueText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hoursToShow.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Text(
                                selectedDayLabel,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 116,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: hoursToShow.length,
                                  itemBuilder: (context, index) {
                                    final hourItem = hoursToShow[index];
                                    final isNightHour =
                                        hourItem.time.hour < 6 ||
                                            hourItem.time.hour >= 19;
                                    final hourInfo = mapWeatherCode(
                                      hourItem.weatherCode,
                                      isDay: !isNightHour,
                                    );
                                    return Container(
                                      width: 82,
                                      margin: const EdgeInsets.only(right: 10),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceWhite
                                            .withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppColors.surfaceWhite
                                              .withOpacity(0.14),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _hourLabel(hourItem.time),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Icon(
                                            hourInfo.icon,
                                            size: 24,
                                            color: hourInfo.accentColor,
                                          ),
                                          Text(
                                            '${hourItem.temperatureC.toStringAsFixed(0)}°C',
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                            if (w.dailyForecast.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              const Text(
                                '7-Day Forecast (Tap a day for hourly)',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...List.generate(w.dailyForecast.length, (index) {
                                final day = w.dailyForecast[index];
                                final isSelected = index == safeIndex;
                                final dayInfo = mapWeatherCode(
                                  day.weatherCode,
                                  isDay: true,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Material(
                                    color: isSelected
                                        ? AppColors.skyAccent.withOpacity(0.24)
                                        : AppColors.surfaceWhite
                                            .withOpacity(0.09),
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        setState(() => _selectedDayIndex = index);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 46,
                                              child: Text(
                                                _weekdayLabel(day.date),
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              dayInfo.icon,
                                              color: dayInfo.accentColor,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                dayInfo.label,
                                                style: const TextStyle(
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${day.minTempC.toStringAsFixed(0)}° / ${day.maxTempC.toStringAsFixed(0)}°C',
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}