import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _search() {
    context.read<WeatherCubit>().fetchWeather(_cityController.text);
  }

  String _weekdayLabel(DateTime date) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[date.weekday - 1];
  }

  String _hourLabel(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    return '$hour:00';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SkyCast')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      labelText: 'Enter city (e.g. Islamabad, Lahore)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _search,
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: BlocBuilder<WeatherCubit, WeatherState>(
                builder: (context, state) {
                  if (state is WeatherInitial) {
                    return const Center(
                      child: Text('Search a city to see current weather.'),
                    );
                  }
                  if (state is WeatherLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is WeatherError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.message,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _search,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is WeatherLoaded) {
                    final w = state.weather;
                    final info = mapWeatherCode(w.weatherCode, isDay: w.isDay);
                    return ListView(
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  w.cityName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                const SizedBox(height: 12),
                                Icon(info.icon, size: 48),
                                const SizedBox(height: 8),
                                Text(
                                  info.label,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${w.temperatureC.toStringAsFixed(1)} °C',
                                  style:
                                      Theme.of(context).textTheme.displaySmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Wind: ${w.windSpeedKmh.toStringAsFixed(1)} km/h',
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (w.hourlyForecast.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Hourly Forecast',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 112,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: w.hourlyForecast.length,
                              itemBuilder: (context, index) {
                                final hourItem = w.hourlyForecast[index];
                                final isNightHour =
                                    hourItem.time.hour < 6 ||
                                        hourItem.time.hour >= 19;
                                final hourInfo = mapWeatherCode(
                                  hourItem.weatherCode,
                                  isDay: !isNightHour,
                                );
                                return Card(
                                  margin: const EdgeInsets.only(right: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(_hourLabel(hourItem.time)),
                                        Icon(hourInfo.icon, size: 24),
                                        Text(
                                          '${hourItem.temperatureC.toStringAsFixed(0)}°C',
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        if (w.dailyForecast.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            '7-Day Forecast',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ...w.dailyForecast.map((day) {
                            final dayInfo = mapWeatherCode(
                              day.weatherCode,
                              isDay: true,
                            );
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(dayInfo.icon),
                                title: Text(
                                  '${_weekdayLabel(day.date)} • ${dayInfo.label}',
                                ),
                                trailing: Text(
                                  '${day.minTempC.toStringAsFixed(0)}° / ${day.maxTempC.toStringAsFixed(0)}°C',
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
    );
  }
}