import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static String get apiKey => dotenv.env['Weather_api_key'] ?? "";

  static Future<Weather?> fetchWeather(double lat, double lon) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather"
        "?lat=$lat&lon=$lon&units=metric&appid=$apiKey";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return null;

    final data = json.decode(res.body);

    return Weather(
      temp: data['main']['temp'].toDouble(),
      condition: data['weather'][0]['main'],
      humidity: data['main']['humidity'],
      windSpeed: data['wind']['speed'].toDouble(),
    );
  }
}
