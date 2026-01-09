import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';

class CityService {
  static const apiKey = "d6d55a5093914ccc857f9f4ac890da64";

  static Future<List<City>> searchCities(String query) async {
    final url =
        "https://api.geoapify.com/v1/geocode/autocomplete"
        "?text=$query&type=city&limit=10&apiKey=$apiKey";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body)['features'] as List;

    return data.map((e) {
      final props = e['properties'];
      return City(
        name: props['city'] ?? props['name'],
        country: props['country'] ?? '',
        lat: props['lat'],
        lon: props['lon'],
        imageUrl: _fallbackImage(props['city'] ?? ''),
      );
    }).toList();
  }

  /// 🖼 Simple image fallback (you can improve later)
  static String _fallbackImage(String city) {
    return "https://source.unsplash.com/600x400/?$city,city";
  }
}
