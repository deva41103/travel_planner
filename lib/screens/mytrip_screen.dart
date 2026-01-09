import 'package:flutter/material.dart';
import '../models/trip_model.dart';
import '../models/day_plan_model.dart';
import '../services/trip_storage_service.dart';

class MyTripScreen extends StatefulWidget {
  const MyTripScreen({super.key});

  @override
  State<MyTripScreen> createState() => _MyTripScreenState();
}

class _MyTripScreenState extends State<MyTripScreen> {
  List<Trip> trips = [];

  @override
  void initState() {
    super.initState();
    loadTrips();
  }

  Future<void> loadTrips() async {
    trips = await TripStorageService.getTrips();
    setState(() {});
  }

  Future<void> deleteTrip(int index) async {
    await TripStorageService.deleteTrip(index);
    loadTrips();
  }

  /// ✏️ EDIT A SPECIFIC DAY
  Future<void> editDay(int tripIndex, int dayIndex) async {
    final trip = trips[tripIndex];
    final day = trip.days[dayIndex];

    final controller =
    TextEditingController(text: day.places.join(", "));

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Day ${day.day}"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Comma separated places",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("Save"),
          ),
        ],
      ),
    );

    if (result == null) return;

    final updatedDays = [...trip.days];
    updatedDays[dayIndex] = DayPlan(
      day: day.day,
      places: result.split(",").map((e) => e.trim()).toList(),
    );

    final updatedTrip = Trip(
      tripName: trip.tripName,
      cityName: trip.cityName,
      startDate: trip.startDate,
      endDate: trip.endDate,
      days: updatedDays,
    );

    await TripStorageService.updateTrip(tripIndex, updatedTrip);
    loadTrips();
  }

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const Center(
        child: Text(
          "No trips saved yet",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🧳 TRIP NAME
                Text(
                  trip.tripName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                /// 📍 CITY + DATES
                Text(
                  "${trip.cityName} · "
                      "${trip.startDate.toLocal().toString().split(" ")[0]} → "
                      "${trip.endDate.toLocal().toString().split(" ")[0]}",
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 12),

                /// 📅 DAY-WISE ITINERARY
                ...trip.days.asMap().entries.map((entry) {
                  final dayIndex = entry.key;
                  final day = entry.value;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Day ${day.day}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ...day.places.map(
                                    (p) => Text("• $p"),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () =>
                              editDay(index, dayIndex),
                        ),
                      ],
                    ),
                  );
                }),

                /// 🗑 DELETE
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteTrip(index),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
