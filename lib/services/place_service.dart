import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

class PlaceService {
  static const apiKey = "d6d55a5093914ccc857f9f4ac890da64";

  static Future<List<Place>> fetchPlaces(double lat, double lon) async {
    final url =
        "https://api.geoapify.com/v2/places"
        "?categories=tourism.sights"
        "&filter=circle:$lon,$lat,10000"
        "&limit=20"
        "&apiKey=$apiKey";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body)['features'] as List;

    return data.map((e) {
      final p = e['properties'];
      return Place(
        name: p['name'] ?? "Unknown place",
        lat: p['lat'],
        lon: p['lon'],
      );
    }).toList();
  }
}
