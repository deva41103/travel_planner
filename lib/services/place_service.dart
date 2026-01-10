import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PlaceService {
  static String get apiKey =>
      dotenv.env['GEOAPIFY_API_KEY'] ?? "";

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
