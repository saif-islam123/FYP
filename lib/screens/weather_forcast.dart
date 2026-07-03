import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Map<String, dynamic>? weatherData;
  String? currentCity;
  bool isLoading = true;
  Timer? _autoUpdateTimer;

  @override
  void initState() {
    super.initState();
    loadCachedWeather();
    getLocationAndWeather();
    _startAutoUpdate();
  }

  @override
  void dispose() {
    _autoUpdateTimer?.cancel();
    super.dispose();
  }

  Future<void> loadCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedWeather = prefs.getString('weatherData');
    final cachedCity = prefs.getString('currentCity');

    if (cachedWeather != null) {
      setState(() {
        weatherData = jsonDecode(cachedWeather);
        currentCity = cachedCity ?? "current_location".tr();
        isLoading = false;
      });
    }
  }

  Future<void> _saveWeatherCache() async {
    final prefs = await SharedPreferences.getInstance();
    if (weatherData != null) {
      await prefs.setString('weatherData', jsonEncode(weatherData));
      if (currentCity != null)
        await prefs.setString('currentCity', currentCity!);
    }
  }

  void _startAutoUpdate() {
    _autoUpdateTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      getLocationAndWeather();
    });
  }

  Future<void> getLocationAndWeather() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await _getCityName(pos.latitude, pos.longitude);
      await _fetchWeather(pos.latitude, pos.longitude);
      await _saveWeatherCache();
    } catch (e) {
      debugPrint("Error fetching weather/location: $e");
    }
  }

  Future<void> _getCityName(double lat, double lon) async {
    try {
      final res = await http.get(
        Uri.parse(
          "https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lon&localityLanguage=en",
        ),
      );
      final data = jsonDecode(res.body);
      setState(() {
        currentCity =
            data["city"] ?? data["locality"] ?? "current_location".tr();
      });
    } catch (e) {
      setState(() => currentCity = "current_location".tr());
    }
  }

  Future<void> _fetchWeather(double lat, double lon) async {
    final url =
        "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&hourly=temperature_2m,precipitation_probability,soil_temperature_54cm,weathercode&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max,weathercode&current_weather=true&timezone=auto";

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final newData = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            weatherData = newData;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Weather fetch failed: $e");
    }
  }

  String getDayName(String date) {
    final dt = DateTime.parse(date);
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return "today".tr();
    }

    // Get localized day name based on current locale
    final dayIndex = dt.weekday;
    switch (dayIndex) {
      case 1:
        return "mon".tr();
      case 2:
        return "tue".tr();
      case 3:
        return "wed".tr();
      case 4:
        return "thu".tr();
      case 5:
        return "fri".tr();
      case 6:
        return "sat".tr();
      case 7:
        return "sun".tr();
      default:
        return DateFormat('EEE').format(dt);
    }
  }

  String getFormattedTime(int hour) {
    final isUrdu = context.locale.languageCode == 'ur';

    if (isUrdu) {
      if (hour == 0) return '12 رات';
      if (hour == 12) return '12 دوپہر';
      if (hour < 12) return '$hour صبح';
      return '${hour - 12} شام';
    } else {
      if (hour == 0) return '12 AM';
      if (hour == 12) return '12 PM';
      if (hour < 12) return '$hour AM';
      return '${hour - 12} PM';
    }
  }

  String irrigationAdvice() {
    if (weatherData == null) return "";
    final rain =
        weatherData!["daily"]["precipitation_probability_max"]?[0] ?? 0;
    return rain > 60
        ? "rain_expected_delay_irrigation".tr()
        : "low_rain_safe_irrigation".tr();
  }

  String windAdvice() {
    if (weatherData == null) return "";
    final wind = weatherData!["current_weather"]?["windspeed"] ?? 0;
    return wind > 20 ? "strong_wind_avoid_spray".tr() : "wind_safe_spray".tr();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: Text(
          "weather_forecast".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body:
          isLoading && weatherData == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _currentWeatherCard(),
                    const SizedBox(height: 20),
                    _farmerAdvisory(),
                    const SizedBox(height: 20),
                    _hourlyForecast(),
                    const SizedBox(height: 20),
                    _dailyForecast(),
                  ],
                ),
              ),
    );
  }

  Widget _currentWeatherCard() {
    if (weatherData == null) return const SizedBox.shrink();

    final temp = weatherData!["current_weather"]?["temperature"] ?? 0.0;
    final weatherCode = weatherData!["current_weather"]?["weathercode"] ?? 0;
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour <= 18;

    final weatherCondition = _getWeatherCondition(weatherCode, isDay);
    final weatherIcon = _getWeatherIcon(weatherCode, isDay);
    final iconColor = _getIconColor(weatherCode, isDay);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            currentCity ?? "location".tr(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Icon(weatherIcon, size: 48, color: iconColor),
          const SizedBox(height: 8),
          Text(
            weatherCondition,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            "${temp.toStringAsFixed(0)}°C",
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 18),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }

  IconData _getWeatherIcon(int code, bool isDay) {
    switch (code) {
      case 0:
        return isDay ? Icons.wb_sunny : Icons.nights_stay;
      case 1:
      case 2:
      case 3:
        return Icons.wb_cloudy;
      case 45:
      case 48:
        return Icons.foggy;
      case 51:
      case 53:
      case 55:
        return Icons.grain;
      case 61:
      case 63:
      case 65:
        return Icons.umbrella;
      case 71:
      case 73:
      case 75:
        return Icons.ac_unit;
      case 95:
      case 96:
      case 99:
        return Icons.flash_on;
      default:
        return Icons.cloud;
    }
  }

  Color _getIconColor(int code, bool isDay) {
    switch (code) {
      case 0:
        return isDay ? Colors.amber : const Color(0xFF9C27B0);
      case 1:
      case 2:
      case 3:
        return Colors.blueGrey;
      case 45:
      case 48:
        return Colors.grey;
      case 51:
      case 53:
      case 55:
        return Colors.lightBlue;
      case 61:
      case 63:
      case 65:
        return Colors.blue;
      case 71:
      case 73:
      case 75:
        return Colors.lightBlueAccent;
      case 95:
      case 96:
      case 99:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getWeatherCondition(int code, bool isDay) {
    switch (code) {
      case 0:
        return isDay ? "clear_sky".tr() : "clear_night".tr();
      case 1:
      case 2:
      case 3:
        return isDay ? "partly_cloudy".tr() : "partly_cloudy_night".tr();
      case 45:
      case 48:
        return "foggy".tr();
      case 51:
      case 53:
      case 55:
        return "drizzle".tr();
      case 61:
      case 63:
      case 65:
        return "rainy".tr();
      case 71:
      case 73:
      case 75:
        return "snowy".tr();
      case 95:
      case 96:
      case 99:
        return "thunderstorm".tr();
      default:
        return "cloudy".tr();
    }
  }

  Widget _farmerAdvisory() {
    if (weatherData == null) return const SizedBox.shrink();
    final soil = weatherData!["hourly"]["soil_temperature_54cm"]?[0] ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "farmer_advisory".tr(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.grass, color: Colors.green),
              const SizedBox(width: 10),
              Expanded(child: Text(irrigationAdvice())),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.air, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(child: Text(windAdvice())),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.thermostat, color: Colors.orange),
              const SizedBox(width: 10),
              Text("${"soil_temp".tr()}: ${soil.toStringAsFixed(1)}°C"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hourlyForecast() {
    if (weatherData == null) return const SizedBox.shrink();
    final temps = weatherData!["hourly"]["temperature_2m"] ?? [];
    final rain = weatherData!["hourly"]["precipitation_probability"] ?? [];
    final time = weatherData!["hourly"]["time"] ?? [];
    final codes = weatherData!["hourly"]["weathercode"] ?? [];
    final nowHour = DateTime.now().hour;

    IconData getWeatherIcon(int code, int hour) {
      bool isDay = hour >= 6 && hour <= 18;
      if (code == 0) return isDay ? Icons.wb_sunny : Icons.nights_stay;
      if (code >= 1 && code <= 3)
        return isDay ? Icons.wb_sunny : Icons.nights_stay;
      if ((code >= 45 && code <= 48) ||
          (code >= 51 && code <= 67) ||
          (code >= 80 && code <= 99))
        return Icons.grain;
      if (code >= 71 && code <= 77) return Icons.ac_unit;
      return Icons.wb_cloudy;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            "todays_forecast".tr(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: temps.length > 24 ? 24 : temps.length,
            itemBuilder: (_, i) {
              final hourVal = DateTime.parse(time[i]).hour;
              final isCurrent = hourVal == nowHour;
              final icon = getWeatherIcon(codes[i], hourVal);
              final timeLabel = getFormattedTime(hourVal);

              return Container(
                width: 85,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: isCurrent ? Colors.green.shade50 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        isCurrent
                            ? Colors.green.shade400
                            : Colors.grey.shade200,
                    width: isCurrent ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        timeLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              isCurrent
                                  ? Colors.green.shade700
                                  : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                      Icon(
                        icon,
                        color:
                            isCurrent ? Colors.green.shade600 : Colors.blueGrey,
                        size: 30,
                      ),
                      Text(
                        "${temps[i].round()}°",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color:
                              isCurrent
                                  ? Colors.green.shade700
                                  : Colors.black87,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.water_drop,
                            size: 12,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            "${rain[i].round()}%",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _dailyForecast() {
    if (weatherData == null) return const SizedBox.shrink();
    final days = weatherData!["daily"]["time"] ?? [];
    final max = weatherData!["daily"]["temperature_2m_max"] ?? [];
    final min = weatherData!["daily"]["temperature_2m_min"] ?? [];
    final rain = weatherData!["daily"]["precipitation_probability_max"] ?? [];
    final codes = weatherData!["daily"]["weathercode"] ?? [];

    IconData getDailyIcon(int code) {
      if (code == 0) return Icons.wb_sunny;
      if (code >= 1 && code <= 3) return Icons.wb_cloudy;
      if ((code >= 45 && code <= 48) ||
          (code >= 51 && code <= 67) ||
          (code >= 80 && code <= 99))
        return Icons.grain;
      if (code >= 71 && code <= 77) return Icons.ac_unit;
      return Icons.cloud;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            "next_7_days".tr(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length > 7 ? 7 : days.length,
          itemBuilder: (_, i) {
            final date = DateTime.parse(days[i]);
            final icon = getDailyIcon(codes[i]);
            final isToday = i == 0;
            final dayName = getDayName(days[i]);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isToday ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isToday ? Colors.green.shade200 : Colors.grey.shade200,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 70,
                    child: Text(
                      dayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isToday ? Colors.green.shade700 : Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    "${date.day}/${date.month}",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Icon(icon, color: Colors.blueGrey, size: 28),
                  SizedBox(
                    width: 80,
                    child: Text(
                      "${max[i].round()}° / ${min[i].round()}°",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.water_drop,
                          size: 14,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          "${rain[i].round()}%",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
