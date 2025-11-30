// lib/main.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Simple professional single-file example using Riverpod + Open-Meteo.
/// Replace lib/main.dart with this file and ensure pubspec.yaml has flutter_riverpod and http.

void main() {
  runApp(const ProviderScope(child: WeatherApp()));
}

/// -------------------- MODELS --------------------
class WeatherModel {
  final String timezone;
  final double currentTemp;
  final int currentWeatherCode;
  final double currentWind;
  final List<String> hourlyTime;
  final List<double> hourlyTemp;
  final List<int> hourlyCode;
  final List<double> hourlyWind;
  final List<String> dailyTime;
  final List<double> dailyMax;
  final List<double> dailyMin;
  final List<int> dailyCode;

  WeatherModel({
    required this.timezone,
    required this.currentTemp,
    required this.currentWeatherCode,
    required this.currentWind,
    required this.hourlyTime,
    required this.hourlyTemp,
    required this.hourlyCode,
    required this.hourlyWind,
    required this.dailyTime,
    required this.dailyMax,
    required this.dailyMin,
    required this.dailyCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final hourly = json['hourly'];
    final daily = json['daily'];

    // daily weathercode may be available as 'weathercode'
    List<int> dailyCodes = [];
    if (daily.containsKey('weathercode')) {
      dailyCodes = List<int>.from(daily['weathercode'].map((e) => (e as num).toInt()));
    } else {
      // fallback: sample hourly codes
      final hourlyCodes = List<int>.from((hourly['weather_code'] as List).map((e) => (e as num).toInt()));
      final days = (daily['time'] as List).length;
      for (var i = 0; i < days; i++) {
        final idx = (i * 24 + 12).clamp(0, hourlyCodes.length - 1);
        dailyCodes.add(hourlyCodes[idx]);
      }
    }

    return WeatherModel(
      timezone: (json['timezone'] ?? 'Asia/Dhaka') as String,
      currentTemp: (current['temperature_2m'] as num).toDouble(),
      currentWeatherCode: (current['weather_code'] as num).toInt(),
      currentWind: (current['wind_speed_10m'] as num).toDouble(),
      hourlyTime: List<String>.from(hourly['time']),
      hourlyTemp: List<double>.from((hourly['temperature_2m'] as List).map((v) => (v as num).toDouble())),
      hourlyCode: List<int>.from((hourly['weather_code'] as List).map((v) => (v as num).toInt())),
      hourlyWind: List<double>.from((hourly['wind_speed_10m'] as List).map((v) => (v as num).toDouble())),
      dailyTime: List<String>.from(daily['time']),
      dailyMax: List<double>.from((daily['temperature_2m_max'] as List).map((v) => (v as num).toDouble())),
      dailyMin: List<double>.from((daily['temperature_2m_min'] as List).map((v) => (v as num).toDouble())),
      dailyCode: dailyCodes,
    );
  }
}

/// -------------------- SERVICE --------------------
class WeatherService {
  /// Builds the Open-Meteo endpoint and fetches weather.
  /// timezone fixed to Asia/Dhaka per assignment.
  Future<WeatherModel> fetch(String lat, String lon) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=$lat&longitude=$lon'
          '&current=temperature_2m,weather_code,wind_speed_10m'
          '&hourly=temperature_2m,weather_code,wind_speed_10m'
          '&daily=temperature_2m_max,temperature_2m_min,weathercode,sunrise,sunset'
          '&forecast_days=10'
          '&timezone=Asia%2FDhaka',
    );

    final r = await http.get(url);
    if (r.statusCode != 200) {
      throw Exception('Failed to load weather data (${r.statusCode})');
    }
    return WeatherModel.fromJson(jsonDecode(r.body));
  }
}

/// -------------------- STATE (Riverpod) --------------------
final weatherNotifierProvider = StateNotifierProvider<WeatherNotifier, WeatherState>(
      (ref) => WeatherNotifier(WeatherService()),
);

class WeatherState {
  final bool loading;
  final String? error;
  final WeatherModel? data;
  final bool isDark;
  final DateTime? lastFetched;

  WeatherState({
    this.loading = false,
    this.error,
    this.data,
    this.isDark = false,
    this.lastFetched,
  });

  WeatherState copyWith({
    bool? loading,
    String? error,
    WeatherModel? data,
    bool? isDark,
    DateTime? lastFetched,
  }) {
    return WeatherState(
      loading: loading ?? this.loading,
      error: error,
      data: data ?? this.data,
      isDark: isDark ?? this.isDark,
      lastFetched: lastFetched ?? this.lastFetched,
    );
  }
}

class WeatherNotifier extends StateNotifier<WeatherState> {
  final WeatherService _service;
  WeatherNotifier(this._service) : super(WeatherState());

  void toggleTheme() => state = state.copyWith(isDark: !state.isDark);

  Future<void> fetch(String lat, String lon) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final data = await _service.fetch(lat, lon);
      state = state.copyWith(loading: false, data: data, lastFetched: DateTime.now());
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

/// -------------------- APP & UI --------------------
class WeatherApp extends ConsumerWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(weatherNotifierProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        brightness: Brightness.dark,
      ),
      themeMode: st.isDark ? ThemeMode.dark : ThemeMode.light,
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends ConsumerStatefulWidget {
  const WeatherHomePage({super.key});
  @override
  ConsumerState<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends ConsumerState<WeatherHomePage> with SingleTickerProviderStateMixin {
  final TextEditingController latController = TextEditingController(text: '23.8103');
  final TextEditingController lonController = TextEditingController(text: '90.4125');
  late final AnimationController _animController;

  @override
  void initState() {
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    super.initState();
  }

  @override
  void dispose() {
    _animController.dispose();
    latController.dispose();
    lonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(weatherNotifierProvider);
    final notifier = ref.read(weatherNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          IconButton(
            onPressed: notifier.toggleTheme,
            icon: Icon(st.isDark ? Icons.dark_mode : Icons.light_mode),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Inputs
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: latController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: lonController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    notifier.fetch(latController.text.trim(), lonController.text.trim());
                    _animController.forward(from: 0);
                  },
                  child: const Text('Fetch'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // State area (loading / error / content)
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _bodyForState(st),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bodyForState(WeatherState st) {
    if (st.loading) {
      return const Center(key: ValueKey('loading'), child: CircularProgressIndicator());
    }

    if (st.error != null) {
      return Center(
        key: const ValueKey('error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 8),
            Text('Error: ${st.error}', textAlign: TextAlign.center),
          ],
        ),
      );
    }

    if (st.data == null) {
      return const Center(key: ValueKey('empty'), child: Text('Enter coordinates and press Fetch'));
    }

    final w = st.data!;
    return SingleChildScrollView(
      key: const ValueKey('content'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current card
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            ),
            child: Row(
              children: [
                weatherIcon(w.currentWeatherCode, size: 64),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${w.currentTemp.toStringAsFixed(0)}°C',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(_weatherDescription(w.currentWeatherCode)),
                    const SizedBox(height: 6),
                    Text('Wind: ${w.currentWind.toStringAsFixed(1)} m/s'),
                    const SizedBox(height: 4),
                    Text('Timezone: ${w.timezone}'),
                  ],
                ),
                const Spacer(),
                // min/max summary for today if available
                if (w.dailyMax.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('H ${w.dailyMax[0].toStringAsFixed(0)}°', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text('L ${w.dailyMin[0].toStringAsFixed(0)}°', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Hourly horizontal list (next 24)
          const Padding(
            padding: EdgeInsets.only(bottom: 8.0),
            child: Text('Hourly Forecast', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: w.hourlyTime.length >= 24 ? 24 : w.hourlyTime.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                return Container(
                  width: 110,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Theme.of(context).cardColor,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(_formatHour(w.hourlyTime[i]), style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      weatherIcon(w.hourlyCode[i], size: 30),
                      const SizedBox(height: 8),
                      Text('${w.hourlyTemp[i].toStringAsFixed(0)}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('W ${w.hourlyWind[i].toStringAsFixed(1)}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // 10-Day vertical list
          const Padding(
            padding: EdgeInsets.only(bottom: 8.0),
            child: Text('10-Day Forecast', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: w.dailyTime.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, i) {
              return ListTile(
                leading: weatherIcon(w.dailyCode[i], size: 30),
                title: Text(_formatDay(w.dailyTime[i])),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${w.dailyMax[i].toStringAsFixed(0)}°', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Text('${w.dailyMin[i].toStringAsFixed(0)}°', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Small helpers
  String _formatHour(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '$h $ampm';
    } catch (_) {
      return iso;
    }
  }

  String _formatDay(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      // e.g., Wed
      return '${_weekdayName(dt.weekday)} ${dt.day}/${dt.month}';
    } catch (_) {
      return iso;
    }
  }

  String _weekdayName(int wd) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(wd - 1) % 7];
  }

  String _weatherDescription(int code) {
    // Simple mapping for user-friendly text.
    if (code == 0) return 'Clear';
    if (code == 1 || code == 2 || code == 3) return 'Partly Cloudy';
    if ([45, 48].contains(code)) return 'Fog';
    if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code)) return 'Rain';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return 'Snow';
    return 'Cloudy';
  }

  Widget weatherIcon(int code, {double size = 36}) {
    // Map Open-Meteo codes -> Material icons (quick, no assets).
    IconData icon;
    Color? color;
    if (code == 0) {
      icon = Icons.wb_sunny;
      color = Colors.amber[600];
    } else if (code == 1 || code == 2 || code == 3) {
      icon = Icons.cloud;
      color = Colors.blueGrey;
    } else if ([45, 48].contains(code)) {
      icon = Icons.blur_on;
      color = Colors.blueGrey;
    } else if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code)) {
      icon = Icons.grain;
      color = Colors.indigo;
    } else if ([71, 73, 75, 77, 85, 86].contains(code)) {
      icon = Icons.ac_unit;
      color = Colors.lightBlue;
    } else {
      icon = Icons.help_outline;
      color = Colors.grey;
    }
    return Icon(icon, size: size, color: color);
  }
}
