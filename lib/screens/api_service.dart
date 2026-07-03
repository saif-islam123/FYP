// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'crop_advice_data.dart';

// class ApiService {
//   static const apiKey = "877dea3a64fa8ffd2418fc315cc17deb";

//   static const double lat = 31.5204;
//   static const double lon = 74.3587;

//   /// WEATHER
//   static Future<Map<String, dynamic>> fetchWeather() async {
//     try {
//       final url = Uri.parse(
//         "https://api.agromonitoring.com/agro/1.0/weather?lat=$lat&lon=$lon&appid=$apiKey",
//       );

//       final response = await http.get(url);

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {};
//     }
//   }

//   /// SOIL DATA
//   static Future<Map<String, dynamic>> fetchSoil() async {
//     try {
//       final url = Uri.parse(
//         "https://api.agromonitoring.com/agro/1.0/soil?lat=$lat&lon=$lon&appid=$apiKey",
//       );

//       final response = await http.get(url);

//       return jsonDecode(response.body);
//     } catch (e) {
//       return {};
//     }
//   }

//   /// FINAL ADVICE
//   static Future<String> generateAdvice(String crop) async {
//     try {
//       final weatherData = await fetchWeather();
//       final soilData = await fetchSoil();

//       final temp = weatherData["main"]?["temp"] ?? "N/A";
//       final humidity = weatherData["main"]?["humidity"] ?? "N/A";

//       final weather =
//           weatherData["weather"] != null && weatherData["weather"].isNotEmpty
//               ? weatherData["weather"][0]["description"]
//               : "N/A";

//       final soilTemp = soilData["t0"] ?? "N/A";
//       final soilMoisture = soilData["moisture"] ?? "N/A";

//       List<String> stages =
//           CropAdviceData.advice[crop] ?? ["No advice available"];

//       return """
// 🌾 Crop: $crop

// 🌤 Weather: $weather
// 🌡 Air Temp: $temp °C
// 💧 Humidity: $humidity %

// 🟤 Soil Temperature: $soilTemp °C
// 🌱 Soil Moisture: $soilMoisture %

// 📅 Crop Lifecycle Advice:
// ${stages.join("\n")}
// """;
//     } catch (e) {
//       return "Failed to load advice for $crop";
//     }
//   }
// }
