import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';

class CityService {
  static const apiKey = "d6d55a5093914ccc857f9f4ac890da64";

  // 🔒 ONE SAFE IMAGE (NO SSL ISSUES)
  static const String fallbackImage =
      "https://images.unsplash.com/photo-1467269204594-9661b134dd2b"
      "?auto=format&fit=crop&w=800&q=80";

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
        name: props['city'] ?? props['name'] ?? "Unknown",
        country: props['country'] ?? "",
        lat: (props['lat'] as num).toDouble(),
        lon: (props['lon'] as num).toDouble(),

        /// 🔥 ALWAYS SAFE IMAGE
        imageUrl: fallbackImage,
      );
    }).toList();
  }
}
