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

  /// ✏️ EDIT DAY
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.travel_explore,
                size: 72, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "No trips yet",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              "Your planned journeys will appear here ✈️",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 14,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🧳 HEADER
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFE6F6F5),
                      child: Icon(Icons.card_travel,
                          color: Color(0xFF0FB9B1)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.tripName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            trip.cityName,
                            style:
                            const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete,
                          color: Colors.red),
                      onPressed: () => deleteTrip(index),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// 📅 DATES
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${trip.startDate.toString().split(" ")[0]} → "
                        "${trip.endDate.toString().split(" ")[0]}",
                    style: const TextStyle(fontSize: 13),
                  ),
                ),

                const SizedBox(height: 18),

                /// 🗓 DAYS
                ...trip.days.asMap().entries.map((entry) {
                  final dayIndex = entry.key;
                  final day = entry.value;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// DAY BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0FB9B1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "Day ${day.day}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        /// PLACES
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              if (day.places.isEmpty)
                                const Text(
                                  "No places added",
                                  style: TextStyle(
                                      color: Colors.grey),
                                )
                              else
                                ...day.places.map(
                                      (p) => Padding(
                                    padding:
                                    const EdgeInsets.only(bottom: 2),
                                    child: Text("• $p"),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        /// EDIT
                        IconButton(
                          icon: const Icon(Icons.edit,
                              color: Color(0xFF0FB9B1)),
                          onPressed: () =>
                              editDay(index, dayIndex),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
