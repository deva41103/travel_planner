import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_model.dart';

class TripStorageService {
  static const String _key = "trips";

  /// 📥 GET ALL TRIPS (SAFE)
  static Future<List<Trip>> getTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);

    if (data == null) return [];

    try {
      final List decoded = jsonDecode(data);
      return decoded
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If old/corrupt data exists, reset safely
      await prefs.remove(_key);
      return [];
    }
  }

  /// 💾 SAVE NEW TRIP
  static Future<void> saveTrip(Trip trip) async {
    final prefs = await SharedPreferences.getInstance();
    final trips = await getTrips();

    trips.add(trip);

    await prefs.setString(
      _key,
      jsonEncode(trips.map((e) => e.toJson()).toList()),
    );
  }

  /// ✏️ UPDATE TRIP
  static Future<void> updateTrip(int index, Trip updatedTrip) async {
    final prefs = await SharedPreferences.getInstance();
    final trips = await getTrips();

    if (index < 0 || index >= trips.length) return;

    trips[index] = updatedTrip;

    await prefs.setString(
      _key,
      jsonEncode(trips.map((e) => e.toJson()).toList()),
    );
  }

  /// 🗑 DELETE TRIP
  static Future<void> deleteTrip(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final trips = await getTrips();

    if (index < 0 || index >= trips.length) return;

    trips.removeAt(index);

    await prefs.setString(
      _key,
      jsonEncode(trips.map((e) => e.toJson()).toList()),
    );
  }

  /// ⚠️ OPTIONAL: CLEAR ALL (DEBUG)
  static Future<void> clearTrips() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
