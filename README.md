# Weather App — Flutter + Open-Meteo

<p align="center">
  <strong>A coordinate-based weather forecast application built with Flutter.</strong><br/>
  Uses Riverpod for state management and the Open-Meteo Forecast API for weather data.
</p>

---

## Table of Contents

- [Overview](#overview)
- [Project Goals](#project-goals)
- [Features](#features)
- [How the App Works](#how-the-app-works)
- [Weather Data Source](#weather-data-source)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [State Management](#state-management)
- [Getting Started](#getting-started)
- [How to Use](#how-to-use)
- [API Request Details](#api-request-details)
- [Quality Checks](#quality-checks)
- [Current Limitations](#current-limitations)
- [Privacy and Permissions](#privacy-and-permissions)
- [Future Improvements](#future-improvements)
- [License](#license)

## Overview

**Weather App** is a Flutter application that retrieves current weather conditions and forecast information for a location using latitude and longitude coordinates.

The app uses the public Open-Meteo Forecast API as its weather data source and Riverpod to manage the weather state. Users can enter coordinates, request weather information, and view current conditions together with hourly and daily forecast summaries.

Dhaka, Bangladesh is configured as the default location:

- Latitude: `23.8103`
- Longitude: `90.4125`

The project is a practical example of connecting a Flutter interface to a REST API, handling asynchronous loading and error states, and presenting time-based forecast data.

## Project Goals

The project demonstrates several common mobile application development concepts:

- Collecting user input through a Flutter interface.
- Sending HTTP requests to a public weather API.
- Parsing remote JSON data into application models.
- Managing asynchronous state with Riverpod.
- Presenting current, hourly, and daily weather information.
- Supporting light and dark application themes.
- Handling loading and error states during network operations.

## Features

### Location by coordinates

The application accepts latitude and longitude values. The default input points to Dhaka, and users can change the coordinates to request data for another location.

The app currently relies on manually supplied coordinates; it does not automatically obtain the device's location.

### Current weather summary

The current weather area presents the key weather values returned by the API, including:

- Current temperature
- Weather condition
- Wind speed
- Daily high and low temperature summary

### Hourly forecast

The app displays hourly forecast cards for up to the next 24 available entries. This gives users a more detailed view of how weather conditions may change during the day.

### Daily forecast

Daily forecast information is presented for up to 10 days, based on the data returned by the API.

### Theme switching

The interface includes a light/dark theme toggle, allowing the user to switch the application's appearance.

### Loading and error states

The interface provides loading feedback while weather information is being requested and an error state when the request cannot be completed.

### Time zone

The API request uses the `Asia/Dhaka` time zone so that forecast timestamps are interpreted in the intended local time zone for the configured default location.

## How the App Works

The main application flow is:

1. The user opens the application.
2. The coordinate fields are initialized with the default Dhaka values.
3. The user can keep the default coordinates or enter another latitude and longitude.
4. The user selects the Fetch action.
5. The application requests forecast data from Open-Meteo.
6. Riverpod exposes the asynchronous request state to the UI.
7. The interface displays the current weather and available hourly/daily forecast information.
8. If the request fails, the app displays an error state instead of silently failing.

## Weather Data Source

Weather information is retrieved from the **Open-Meteo Forecast API**.

Official documentation:

- [Open-Meteo Forecast API](https://open-meteo.com/en/docs)

Open-Meteo provides forecast data through HTTP requests. The application uses latitude and longitude to identify the requested location and asks the API for the weather variables required by the interface.

Weather data is provided by an external service. Availability, forecast accuracy, supported variables, and usage conditions are governed by that service.

Review the current Open-Meteo terms and attribution requirements before distributing the application.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI framework |
| Dart | Application programming language |
| Riverpod / flutter_riverpod | State management |
| HTTP | REST API communication |
| Open-Meteo | Weather forecast data provider |
| Flutter SVG | SVG rendering dependency |
| Animated Text Kit | Text animation dependency declared in the project |

The current implementation keeps the models, API service, Riverpod state, and UI in a single Dart source file. This is simple for a small project, though a larger application would benefit from separating these responsibilities into dedicated files.

## Project Structure

```text
weather_app/
├── lib/
│   └── main.dart       # Models, API service, Riverpod state, and UI
├── assets/
│   └── icons/          # Asset directory declared in pubspec.yaml
├── test/               # Flutter test directory
├── pubspec.yaml        # Dependencies and SDK constraints
└── README.md
```

### Main source responsibilities

The current `lib/main.dart` contains the primary application implementation:

- Weather data model definitions.
- Open-Meteo request and response handling.
- Riverpod provider/state logic.
- Main weather screen and forecast presentation.
- Theme-related UI behavior.

As the project grows, these responsibilities can be separated into `models/`, `services/`, `providers/`, and `screens/` directories.

## State Management

The project uses Riverpod through the `flutter_riverpod` package.

The purpose of state management in this app is to keep the UI synchronized with the asynchronous weather request. A typical request has three user-visible states:

- **Loading:** a request is in progress.
- **Data:** weather information has been received and parsed.
- **Error:** the request failed or usable data could not be obtained.

Keeping request state outside individual presentation widgets helps avoid duplicating network logic across the interface.

## Getting Started

### Prerequisites

- Flutter SDK with Dart SDK `>=3.2.0 <4.0.0`
- Git
- Android Studio or VS Code with Flutter and Dart extensions
- A connected Android/iOS device or emulator
- Internet access

Verify your Flutter environment:

```bash
flutter doctor
```

### Clone the repository

```bash
git clone https://github.com/nurul-00/weather_app.git
cd weather_app
```

### Install dependencies

```bash
flutter pub get
```

### Run the application

```bash
flutter run
```

To see connected targets:

```bash
flutter devices
```

To run on a selected device:

```bash
flutter run -d <device-id>
```

## How to Use

1. Launch the application.
2. Review the prefilled latitude and longitude values for Dhaka.
3. Enter a different latitude and longitude if you want to check another location.
4. Select **Fetch** to request weather data.
5. Wait for the current conditions and forecast cards to load.
6. Review the hourly and daily forecast information.
7. Use the theme control in the app bar to switch between light and dark appearance.

### Coordinate input guidance

Latitude must be between `-90` and `90`, and longitude must be between `-180` and `180`. Enter numeric values in the expected format. Adding explicit validation and clearer input hints is a useful future improvement.

## API Request Details

The application sends an HTTP request to the Open-Meteo Forecast API using the supplied coordinates and the weather variables required by the UI.

The request is configured to use the `Asia/Dhaka` time zone. This is appropriate for the default Dhaka location, but users entering coordinates in other time zones may benefit from selecting or automatically resolving the corresponding time zone in a future version.

Because the API is external, requests require an internet connection. The app should not assume that every request will succeed.

## Quality Checks

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Build an Android release APK:

```bash
flutter build apk --release
```

These commands describe useful local validation steps; they do not claim that every platform build or test has been executed for every revision.

## Current Limitations

- **Manual location input:** The app does not request GPS permission or automatically detect device location.
- **No saved locations:** Users cannot currently manage a list of favorite cities or coordinate presets.
- **No offline cache:** Previously fetched weather data is not documented as being stored for offline access.
- **Single-file implementation:** Models, networking, state, and UI are currently grouped in `lib/main.dart`.
- **Fixed time zone:** The request uses `Asia/Dhaka`, which may not match coordinates entered for a different region.
- **Network dependency:** Current weather and forecast requests require internet access.
- **Limited request recovery:** More detailed retry behavior, timeout handling, and input validation would improve resilience.

## Privacy and Permissions

The current workflow uses coordinates entered by the user. It does not automatically access the device's GPS location, so location permission is not required for the documented coordinate-entry flow.

If automatic location is introduced later:

- Request permission only when the user invokes a location-based feature.
- Explain why location is needed.
- Handle denied and permanently denied permission states.
- Avoid collecting or storing location history unnecessarily.
- Provide a manual coordinate or city-search alternative.

## Future Improvements

Potential improvements for a more complete weather product include:

1. Split the single source file into models, services, providers, and screens.
2. Add latitude/longitude validation and helpful input error messages.
3. Add city search and saved locations.
4. Add optional GPS-based current location with clear permission handling.
5. Resolve the correct time zone for the selected coordinates.
6. Add retry controls and request timeout handling.
7. Cache the most recent successful response for offline viewing.
8. Add unit tests for JSON parsing and weather calculations.
9. Add widget tests for loading, success, and error states.
10. Add CI checks for formatting, static analysis, and automated tests.

## License

No explicit open-source license is currently specified in this repository. Unless a license is added, the source remains subject to the repository owner's rights. Contact the owner before reusing or redistributing the project.
