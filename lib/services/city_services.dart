import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';

class CityService {
  static String get geoApiKey =>
      dotenv.env['GEOAPIFY_API_KEY'] ?? "";

  static String get unsplashKey =>
      dotenv.env['UNSPLASH_API_KEY'] ?? "";

  static const fallbackImage =
      "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee";

  /// 🔍 SEARCH CITIES + REAL IMAGES
  static Future<List<City>> searchCities(String query) async {
    final geoUrl =
        "https://api.geoapify.com/v1/geocode/autocomplete"
        "?text=$query&type=city&limit=10&apiKey=$geoApiKey";

    final geoRes = await http.get(Uri.parse(geoUrl));
    if (geoRes.statusCode != 200) return [];

    final List features =
    json.decode(geoRes.body)['features'];

    List<City> cities = [];

    for (var e in features) {
      final props = e['properties'];

      final cityName = props['city'] ?? props['name'];
      if (cityName == null) continue;

      final image = await _fetchCityImage(cityName);

      cities.add(
        City(
          name: cityName,
          country: props['country'] ?? "",
          lat: (props['lat'] as num).toDouble(),
          lon: (props['lon'] as num).toDouble(),
          imageUrl: image,
        ),
      );
    }

    return cities;
  }

  /// 🖼 GET REAL IMAGE FROM UNSPLASH
  static Future<String> _fetchCityImage(String city) async {
    try {
      final url =
          "https://api.unsplash.com/search/photos"
          "?query=$city city&per_page=1&client_id=$unsplashKey";

      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) return fallbackImage;

      final data = json.decode(res.body);
      if (data['results'].isEmpty) return fallbackImage;

      return data['results'][0]['urls']['regular'];
    } catch (_) {
      return fallbackImage;
    }
  }
}
