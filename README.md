# Weather App — Flutter + Open-Meteo

A single-screen Flutter weather application that fetches current conditions and forecast data from the Open-Meteo Forecast API using user-provided latitude and longitude coordinates.

## Implemented Features

- Fetch weather data using latitude and longitude inputs
- Default coordinates point to Dhaka, Bangladesh (`23.8103`, `90.4125`)
- Current temperature, weather condition, wind speed, and daily high/low summary
- Hourly forecast cards (up to the next 24 entries)
- Daily forecast data for up to 10 days
- Light and dark theme toggle
- Loading and error states
- Asia/Dhaka timezone in the API request

## Technology

- Flutter and Dart
- Riverpod (`flutter_riverpod`) for state management
- HTTP for Open-Meteo API requests
- Flutter SVG and Animated Text Kit dependencies are declared in `pubspec.yaml`

## Project Structure

```text
lib/
  main.dart       # Models, API service, Riverpod state, and UI
assets/icons/     # Asset directory declared in pubspec.yaml
pubspec.yaml     # Flutter dependencies and SDK constraints
```

The current implementation is intentionally contained in a single Dart source file.

## Requirements

- Flutter SDK with Dart SDK `>=3.2.0 <4.0.0`
- Internet access to reach `api.open-meteo.com`

## Getting Started

```bash
git clone https://github.com/nurul-00/weather_app.git
cd weather_app
flutter pub get
flutter run
```

## How to Use

1. Launch the application.
2. Enter a latitude and longitude (Dhaka coordinates are prefilled).
3. Select **Fetch** to request weather data.
4. Use the app-bar theme button to switch between light and dark appearance.

## API and Attribution

Weather data is requested from the public Open-Meteo Forecast API. Review the current Open-Meteo terms and attribution requirements before distributing the application. The app currently uses coordinates entered by the user; it does not automatically detect the device's GPS location.

## Current Limitations

- No automatic location permission or GPS lookup.
- No saved locations or offline weather cache.
- API/network failures are shown in the UI; production use should add more detailed retry and validation behavior.
- The source currently keeps models, service, state management, and UI in `lib/main.dart`; these can be separated into maintainable modules as the project grows.

## Quality Checks

```bash
flutter analyze
flutter test
```

## License

No explicit open-source license is currently specified. Unless a license is added, all rights remain with the repository owner.
