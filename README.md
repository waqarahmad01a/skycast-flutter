# skycast-flutter

Flutter weather app showing current conditions, hourly updates, and 7-day forecast.

I built this to practice feature-first Clean Architecture and Cubit state management with live data from Open-Meteo (`dio`).

## What I Built
- City search with loading, error, and retry states.
- Current weather card with temperature (°C), wind speed (km/h), weather labels, day/night icons, and a centralized `AppColors` class.
- 7-day forecast where tapping any day updates the hourly forecast strip in 12-hour (AM/PM) time.

## Folders & Flow
- `lib/core/` — API constants, failures/exceptions, and `AppColors`
- `lib/features/weather/domain/` — entities, repository contract, and use case
- `lib/features/weather/data/` — Open-Meteo geocoding & forecast calls, models, and repository impl
- `lib/features/weather/presentation/` — `WeatherCubit`, states, screen, and weather code/icon mapping

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```