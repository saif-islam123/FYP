// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:geolocator/geolocator.dart';
// import 'package:intl/intl.dart';

// class SmartCropHome extends StatefulWidget {
//   const SmartCropHome({super.key});

//   @override
//   State<SmartCropHome> createState() => _SmartCropHomeState();
// }

// class _SmartCropHomeState extends State<SmartCropHome>
//     with AutomaticKeepAliveClientMixin {
//   // ✅ Weather data
//   String city = "Fetching...";
//   String temperature = "--°C";
//   String condition = "--";
//   String humidity = "--%";
//   String windSpeed = "-- km/h";
//   bool isDay = true;
//   bool isLoading = true;
//   String errorMessage = "";
//   final String apiKey = "5d0cd9ceb3dadb79b4cb273ef03d7db8";

//   bool _hasFetchedWeather = false;

//   @override
//   bool get wantKeepAlive => true; // ✅ keeps screen alive on tab switch

//   @override
//   void initState() {
//     super.initState();
//     _checkPermissionAndFetch();
//   }

//   Future<void> _checkPermissionAndFetch() async {
//     if (_hasFetchedWeather) return; // ✅ prevent re-fetch on rebuild

//     setState(() {
//       isLoading = true;
//       errorMessage = "";
//     });

//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         setState(() {
//           city = "Location Disabled";
//           condition = "Enable location services";
//           isLoading = false;
//         });
//         return;
//       }

//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//       }
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         setState(() {
//           city = "Permission Denied";
//           condition = "Allow location access";
//           isLoading = false;
//         });
//         return;
//       }

//       await fetchWeather();
//       _hasFetchedWeather = true;
//     } catch (e) {
//       setState(() {
//         city = "Error";
//         condition = "Couldn't get location";
//         errorMessage = e.toString();
//         isLoading = false;
//       });
//     }
//   }

//   Future<void> fetchWeather() async {
//     try {
//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.best,
//       );

//       final weatherUrl = Uri.parse(
//         "https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric",
//       );

//       final weatherResponse = await http.get(weatherUrl);
//       if (weatherResponse.statusCode != 200) {
//         throw Exception("Weather API error");
//       }

//       final weatherData = json.decode(weatherResponse.body);

//       final geoUrl = Uri.parse(
//         "https://api.openweathermap.org/geo/1.0/reverse?lat=${position.latitude}&lon=${position.longitude}&limit=1&appid=$apiKey",
//       );
//       final geoResponse = await http.get(geoUrl);

//       String cityName = "Unknown";
//       if (geoResponse.statusCode == 200) {
//         final geoData = json.decode(geoResponse.body);
//         if (geoData is List && geoData.isNotEmpty) {
//           cityName = geoData[0]['name'] ?? "Unknown";
//         }
//       }

//       final currentTime = DateTime.now().millisecondsSinceEpoch / 1000;
//       final sunrise = weatherData['sys']['sunrise']?.toDouble() ?? 0;
//       final sunset = weatherData['sys']['sunset']?.toDouble() ?? 0;

//       setState(() {
//         city = cityName;
//         temperature = "${weatherData['main']['temp'].round()}°C";
//         condition = weatherData['weather'][0]['main'];
//         humidity = "${weatherData['main']['humidity']}%";
//         windSpeed = "${(weatherData['wind']['speed']).toStringAsFixed(1)} km/h";
//         isDay = currentTime > sunrise && currentTime < sunset;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         errorMessage = "Failed to fetch weather: $e";
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context); // ✅ must be at very top

//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F8F6),
//       body: SingleChildScrollView(
//         physics: const NeverScrollableScrollPhysics(), // ✅ no scroll delay
//         child: Stack(
//           clipBehavior: Clip.none,
//           children: [
//             _buildImageHeader(context),
//             Positioned(
//               top: MediaQuery.of(context).size.height * 0.25,
//               left: 0,
//               right: 0,
//               child: Column(
//                 children: [
//                   _buildWeatherCard(),
//                   const SizedBox(height: 10),
//                   _buildActionsSection(),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // 🌾 Header Section
//   Widget _buildImageHeader(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       height: MediaQuery.of(context).size.height * 0.3,
//       decoration: const BoxDecoration(
//         image: DecorationImage(
//           image: AssetImage("images/new_reduce.jpg"),
//           fit: BoxFit.cover,
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//         ),
//       ),
//       padding: EdgeInsets.only(
//         top: MediaQuery.of(context).padding.top + 0,
//         left: 20,
//         right: 20,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: const [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Hello, Farmer 👋",
//                 style: TextStyle(
//                   fontSize: 26,
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   shadows: [
//                     Shadow(
//                       offset: Offset(1, 1),
//                       blurRadius: 4,
//                       color: Colors.black54,
//                     ),
//                   ],
//                 ),
//               ),
//               Icon(Icons.notifications, color: Colors.white, size: 30),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // 🌤 Weather Card
//   Widget _buildWeatherCard() {
//     return Center(
//       child: Container(
//         height: 240,
//         width: MediaQuery.of(context).size.width * 0.85,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(22),
//           image: DecorationImage(
//             image: AssetImage(isDay ? "images/day1.jpg" : "images/image.png"),
//             fit: BoxFit.cover,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black26.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 5),
//             ),
//           ],
//         ),
//         child: Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(22),
//             gradient: LinearGradient(
//               colors: [
//                 Colors.black.withOpacity(0.35),
//                 Colors.black.withOpacity(0.15),
//               ],
//               begin: Alignment.bottomCenter,
//               end: Alignment.topCenter,
//             ),
//           ),
//           child:
//           // isLoading
//           //     ? const Center(
//           //       child: CircularProgressIndicator(color: Colors.white),
//           //     )
//           Padding(
//             padding: const EdgeInsets.symmetric(
//               horizontal: 16.0,
//               vertical: 12.0,
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // 🔹 City and Date
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: Text(
//                         city,
//                         style: const TextStyle(
//                           fontSize: 19,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     Text(
//                       DateFormat('EEE, MMM d').format(DateTime.now()),
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: Colors.white70,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 5),

//                 // 🔹 Temperature + Icon + Condition
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     // Left side: Temperature + Condition
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           temperature,
//                           style: const TextStyle(
//                             fontSize: 38,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(height: 1),
//                         Text(
//                           condition,
//                           style: const TextStyle(
//                             fontSize: 17,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ],
//                     ),

//                     // Right side: Correct sun or moon orientation 🌙
//                     Transform(
//                       alignment: Alignment.center,
//                       transform: Matrix4.rotationY(
//                         isDay ? 0 : 3.1416,
//                       ), // ✅ flips moon to face right
//                       child: Icon(
//                         _getWeatherIcon(),
//                         color:
//                             isDay
//                                 ? Colors.yellowAccent
//                                 : Colors.white.withOpacity(0.9),
//                         size: 50,
//                       ),
//                     ),
//                   ],
//                 ),

//                 const Spacer(),

//                 // 🔹 Weather details
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     _buildWeatherDetail(Icons.water_drop, "Humidity", humidity),
//                     _buildWeatherDetail(Icons.air, "Wind", windSpeed),
//                     _buildWeatherDetail(Icons.thermostat, "Temp", temperature),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   IconData _getWeatherIcon() {
//     final c = condition.toLowerCase();
//     if (c.contains('rain')) return Icons.beach_access;
//     if (!isDay) return Icons.nightlight_round;
//     if (c.contains('cloud')) return Icons.cloud;
//     return Icons.wb_sunny;
//   }

//   Widget _buildWeatherDetail(IconData icon, String label, String value) {
//     return Column(
//       children: [
//         Icon(icon, color: Colors.white70, size: 18),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: const TextStyle(color: Colors.white70, fontSize: 11),
//         ),
//         Text(
//           value,
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//             fontSize: 13,
//           ),
//         ),
//       ],
//     );
//   }

//   // 🌾 Actions Section
//   Widget _buildActionsSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 36.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Actions",
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 8), // ✅ smaller gap between text & grid
//           GridView.count(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             crossAxisCount: 2,
//             mainAxisSpacing: 8,
//             crossAxisSpacing: 10,
//             childAspectRatio: 1.15,
//             padding: EdgeInsets.zero,
//             children: [
//               _buildActionCard(
//                 Icons.camera_alt,
//                 "Detect Disease",
//                 "Use Camera",
//               ),
//               _buildActionCard(Icons.agriculture, "Crop Advice", "Get Advice"),
//               _buildActionCard(
//                 Icons.grass,
//                 "Fertilizer Advice",
//                 "Optimize Use",
//               ),
//               _buildActionCard(Icons.history, "History", "View Detections"),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionCard(IconData icon, String title, String subtitle) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12.withOpacity(0.05),
//             blurRadius: 5,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             height: 45,
//             width: 45,
//             decoration: const BoxDecoration(
//               color: Color(0xFFD9F1D1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, size: 26, color: Colors.green),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             title,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//               fontSize: 14,
//             ),
//           ),
//           const SizedBox(height: 3),
//           Text(
//             subtitle,
//             style: const TextStyle(color: Colors.black54, fontSize: 11),
//           ),
//         ],
//       ),
//     );
//   }
// }
