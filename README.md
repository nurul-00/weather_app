# Weather App — Flutter

A Flutter weather application configured to use the Open-Meteo weather service. The package configuration includes Riverpod for state management, HTTP for network requests, SVG support, and animated text.

## Features and Architecture
- Weather data integration configured around Open-Meteo
- Riverpod-based state management
- HTTP networking
- SVG icon assets and animated text presentation

## Technology
- Flutter and Dart
- Riverpod
- HTTP
- Open-Meteo API
- flutter_svg and animated_text_kit

## Setup
```bash
git clone https://github.com/nurul-00/weather_app.git
cd weather_app
flutter pub get
flutter run
```

## Assets
The app declares `assets/icons/` in `pubspec.yaml`. Keep required icon assets in that directory.

## Quality Checks
```bash
flutter analyze
flutter test
```

## API and Attribution
Review the current source for the exact Open-Meteo endpoints and attribution requirements. Do not add private API keys to source control. No license is currently specified.
