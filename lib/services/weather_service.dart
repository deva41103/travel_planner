import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const apiKey = "c2f4f271b0a52955fcc60b8580c5dc33";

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
