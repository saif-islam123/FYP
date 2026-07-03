import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartcrop_care/screens/crop_select_screen.dart';
import 'package:smartcrop_care/screens/detectdisease_screen.dart';
import 'package:smartcrop_care/screens/fertilization_advice_screen.dart';
import 'package:smartcrop_care/screens/history_screen.dart';

class SmartCropHome extends StatefulWidget {
  const SmartCropHome({super.key});

  @override
  State<SmartCropHome> createState() => _SmartCropHomeState();
}

class _SmartCropHomeState extends State<SmartCropHome>
    with AutomaticKeepAliveClientMixin {
  String city = "Fetching...";
  String temperature = "--°C";
  String condition = "--";
  String humidity = "--%";
  String windSpeed = "-- km/h";
  bool isDay = true;
  bool isLoading = true;
  String errorMessage = "";
  final String apiKey = "5d0cd9ceb3dadb79b4cb273ef03d7db8";
  bool _isFetching = false;
  String userName = "Loading...";

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      precacheImage(const AssetImage("images/day1.jpg"), context);
      precacheImage(const AssetImage("images/image.png"), context);
    });
    _loadCachedWeather();
    _fetchWeatherInBackground();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    String? cachedName = prefs.getString('smartcrop_username');

    if (cachedName != null && cachedName.isNotEmpty) {
      setState(() {
        userName = cachedName;
      });
    }

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        DocumentSnapshot userDoc =
            await FirebaseFirestore.instance
                .collection('users')
                .doc(currentUser.uid)
                .get();

        String fetchedName = "User";
        if (userDoc.exists && userDoc['name'] != null) {
          fetchedName = userDoc['name'];
        }

        if (fetchedName != userName) {
          setState(() {
            userName = fetchedName;
          });
          await prefs.setString('smartcrop_username', fetchedName);
        }
      }
    } catch (e) {
      debugPrint("Error fetching user name: $e");
    }
  }

  Future<void> _loadCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedWeather = prefs.getString('smartcrop_weather');

    if (cachedWeather != null) {
      final data = jsonDecode(cachedWeather);
      setState(() {
        city = data['city'] ?? "Fetching...";
        temperature = data['temperature'] ?? "--°C";
        condition = data['condition'] ?? "--";
        humidity = data['humidity'] ?? "--%";
        windSpeed = data['windSpeed'] ?? "-- km/h";
        isDay = data['isDay'] ?? true;
        isLoading = false;
      });
    }
  }

  Future<void> _fetchWeatherInBackground() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse)
        return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      final weatherUrl = Uri.parse(
        "https://api.open-meteo.com/v1/forecast?"
        "latitude=${position.latitude}&longitude=${position.longitude}"
        "&current_weather=true"
        "&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m"
        "&timezone=auto",
      );
      final weatherResponse = await http.get(weatherUrl);
      if (weatherResponse.statusCode != 200) return;

      final weatherData = json.decode(weatherResponse.body);
      final currentWeather = weatherData['current_weather'];

      final now = DateTime.now();
      final hourlyTimes = List<String>.from(weatherData['hourly']['time']);
      final currentIndex = hourlyTimes.indexWhere(
        (t) => t.startsWith(now.toIso8601String().substring(0, 13)),
      );

      double temp = currentWeather['temperature']?.toDouble() ?? 0;
      double wind = currentWeather['windspeed']?.toDouble() ?? 0;

      double humidityValue = 0;
      if (currentIndex != -1) {
        humidityValue =
            weatherData['hourly']['relative_humidity_2m'][currentIndex]
                ?.toDouble() ??
            0;
      }

      bool dayTime = currentWeather['is_day'] == 1;
      int weatherCode = currentWeather['weathercode'] ?? 0;
      String conditionText = _mapWeatherCodeToCondition(weatherCode);

      final geoUrl = Uri.parse(
        "https://api.openweathermap.org/geo/1.0/reverse?lat=${position.latitude}&lon=${position.longitude}&limit=1&appid=$apiKey",
      );
      final geoResponse = await http.get(geoUrl);
      String cityName = "Unknown";
      if (geoResponse.statusCode == 200) {
        final geoData = json.decode(geoResponse.body);
        if (geoData is List && geoData.isNotEmpty) {
          cityName = geoData[0]['name'] ?? cityName;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'smartcrop_weather',
        jsonEncode({
          'city': cityName,
          'temperature': "${temp.round()}°C",
          'condition': conditionText,
          'humidity': "${humidityValue.round()}%",
          'windSpeed': "${wind.toStringAsFixed(1)} km/h",
          'isDay': dayTime,
        }),
      );

      if (!mounted) return;
      setState(() {
        city = cityName;
        temperature = "${temp.round()}°C";
        windSpeed = "${wind.toStringAsFixed(1)} km/h";
        humidity = "${humidityValue.round()}%";
        isDay = dayTime;
        condition = conditionText;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Background weather fetch failed: $e");
    } finally {
      _isFetching = false;
    }
  }

  String _mapWeatherCodeToCondition(int code) {
    switch (code) {
      case 0:
        return "Clear sky";
      case 1:
      case 2:
      case 3:
        return "Partly cloudy";
      case 45:
      case 48:
        return "Foggy";
      case 51:
      case 53:
      case 55:
        return "Drizzle";
      case 56:
      case 57:
        return "Freezing drizzle";
      case 61:
      case 63:
      case 65:
        return "Rainy";
      case 66:
      case 67:
        return "Freezing rain";
      case 71:
      case 73:
      case 75:
        return "Snow";
      case 77:
        return "Snow grains";
      case 80:
      case 81:
      case 82:
        return "Rain showers";
      case 85:
      case 86:
        return "Snow showers";
      case 95:
        return "Thunderstorm";
      case 96:
      case 99:
        return "Thunderstorm with hail";
      default:
        return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${"welcome".tr()}, $userName",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4CAF50),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications),
            color: Colors.white,
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF6F8F6),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildImageHeader(context),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Column(
                children: [
                  _buildWeatherCard(),
                  const SizedBox(height: 10),
                  _buildActionsSection(),
                  const SizedBox(height: 20),
                  _buildCropTipsSection(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.3,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("images/cropbanner1.png"),
          fit: BoxFit.cover,
          alignment: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    return Center(
      child: Container(
        height: 200,
        width: MediaQuery.of(context).size.width * 0.81,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          image: DecorationImage(
            image:
                isDay
                    ? const AssetImage("images/day1.jpg")
                    : const AssetImage("images/image.png"),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.35),
                Colors.black.withOpacity(0.15),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        city,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      DateFormat('EEE, MMM d').format(DateTime.now()),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          temperature,
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          condition,
                          style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(isDay ? 0 : 3.1416),
                      child: Icon(
                        _getWeatherIcon(),
                        color:
                            isDay
                                ? Colors.yellowAccent
                                : Colors.white.withOpacity(0.9),
                        size: 50,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildWeatherDetail(
                      Icons.water_drop,
                      "humidity".tr(),
                      humidity,
                    ),
                    _buildWeatherDetail(Icons.air, "wind".tr(), windSpeed),
                    _buildWeatherDetail(
                      Icons.thermostat,
                      "temp".tr(),
                      temperature,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getWeatherIcon() {
    final c = condition.toLowerCase();
    if (c.contains('rain')) return Icons.beach_access;
    if (!isDay) return Icons.nightlight_round;
    if (c.contains('cloud')) return Icons.cloud;
    return Icons.wb_sunny;
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    Widget _buildActionCard(
      IconData icon,
      String title,
      String subtitle, {
      VoidCallback? onTap,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black12.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: const BoxDecoration(
                  color: Color(0xFFD9F1D1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 26, color: Colors.green),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.black54, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "actions".tr(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 10,
            childAspectRatio: 0.99,
            padding: EdgeInsets.zero,
            children: [
              _buildActionCard(
                Icons.camera_alt,
                "detect_disease".tr(),
                "use_camera".tr(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CropCareScreen()),
                  );
                },
              ),
              _buildActionCard(
                Icons.agriculture,
                "crop_advice".tr(),
                "get_advice".tr(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CropSelectionScreen()),
                  );
                },
              ),
              _buildActionCard(
                Icons.grass,
                "fertilizer_advice".tr(),
                "optimize_use".tr(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FertilizerAdviceScreen()),
                  );
                },
              ),
              _buildActionCard(
                Icons.history,
                "history".tr(),
                "view_detections".tr(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AnalysisHistoryScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCropTipsSection() {
    final List<Map<String, dynamic>> cropTips = [
      {
        'title': 'crop_tip_1_title'.tr(),
        'subtitle': 'crop_tip_1_subtitle'.tr(),
        'description': 'crop_tip_1_description'.tr(),
        'image': 'images/water.jpeg',
      },
      {
        'title': 'crop_tip_2_title'.tr(),
        'subtitle': 'crop_tip_2_subtitle'.tr(),
        'description': 'crop_tip_2_description'.tr(),
        'image': 'images/fertilizer.jpeg',
      },
      {
        'title': 'crop_tip_3_title'.tr(),
        'subtitle': 'crop_tip_3_subtitle'.tr(),
        'description': 'crop_tip_3_description'.tr(),
        'image': 'images/pestcontrol.jpeg',
      },
      {
        'title': 'crop_tip_4_title'.tr(),
        'subtitle': 'crop_tip_4_subtitle'.tr(),
        'description': 'crop_tip_4_description'.tr(),
        'image': 'images/soilhealth.jpg',
      },
      {
        'title': 'crop_tip_5_title'.tr(),
        'subtitle': 'crop_tip_5_subtitle'.tr(),
        'description': 'crop_tip_5_description'.tr(),
        'image': 'images/purning.jpeg',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 33.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "crop_tips".tr(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,

            child: ListView.separated(
              scrollDirection: Axis.horizontal,

              itemCount: cropTips.length,

              separatorBuilder: (context, index) => const SizedBox(width: 16),

              itemBuilder: (context, index) {
                final tip = cropTips[index];

                return Container(
                  width: 290,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),

                    image: DecorationImage(
                      image: AssetImage(tip['image']),

                      fit: BoxFit.cover,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),

                        blurRadius: 8,

                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),

                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,

                        end: Alignment.topCenter,

                        colors: [
                          Colors.black.withOpacity(0.85),

                          Colors.black.withOpacity(0.45),

                          Colors.transparent,
                        ],
                      ),
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,

                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          tip['title'],

                          maxLines: 2,

                          overflow: TextOverflow.ellipsis,

                          style: const TextStyle(
                            fontSize: 20,

                            fontWeight: FontWeight.bold,

                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          tip['subtitle'],

                          maxLines: 2,

                          overflow: TextOverflow.ellipsis,

                          style: const TextStyle(
                            fontSize: 15,

                            fontWeight: FontWeight.w600,

                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Flexible(
                          child: Text(
                            tip['description'],

                            maxLines: 4,

                            overflow: TextOverflow.ellipsis,

                            style: const TextStyle(
                              fontSize: 13,

                              height: 1.4,

                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
