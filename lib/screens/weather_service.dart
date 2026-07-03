// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class WeatherService {
//   final String apiKey = "YOUR_API_KEY"; // replace with your key

//   Future<Map<String, dynamic>?> getWeather(double lat, double lon) async {
//     final url =
//         "https://api.openweathermap.org/data/2.5/onecall?lat=$lat&lon=$lon&units=metric&exclude=minutely&appid=$apiKey";

//     final response = await http.get(Uri.parse(url));

//     if (response.statusCode == 200) {
//       return jsonDecode(response.body);
//     } else {
//       return null;
//     }
//   }
// }
