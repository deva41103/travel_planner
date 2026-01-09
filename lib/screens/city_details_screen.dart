import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/city_model.dart';
import '../models/place_model.dart';
import '../models/day_plan_model.dart';
import '../models/trip_model.dart';
import '../models/weather_model.dart';

import '../services/place_service.dart';
import '../services/weather_service.dart';
import '../services/trip_storage_service.dart';

const fallbackImage =
    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee";

class CityDetailsScreen extends StatefulWidget {
  final City city;
  const CityDetailsScreen({super.key, required this.city});

  @override
  State<CityDetailsScreen> createState() => _CityDetailsScreenState();
}

class _CityDetailsScreenState extends State<CityDetailsScreen> {
  List<Place> places = [];
  List<DayPlan> days = [];
  int selectedDay = 0;

  DateTime? startDate;
  DateTime? endDate;
  final TextEditingController tripNameController = TextEditingController();

  bool loadingPlaces = true;
  Weather? weather;

  @override
  void initState() {
    super.initState();
    loadPlaces();
    loadWeather();
  }

  int totalDays() =>
      startDate == null || endDate == null
          ? 0
          : endDate!.difference(startDate!).inDays + 1;

  bool isPlaceAddedAnywhere(String placeName) {
    return days.any((day) => day.places.contains(placeName));
  }

  int? getDayIndexWherePlaceAdded(String placeName) {
    for (int i = 0; i < days.length; i++) {
      if (days[i].places.contains(placeName)) {
        return i;
      }
    }
    return null;
  }

  void removePlaceFromDay(String placeName) {
    final index = getDayIndexWherePlaceAdded(placeName);
    if (index != null) {
      setState(() {
        days[index].places.remove(placeName);
      });
    }
  }

  void generateDays() {
    days = List.generate(
      totalDays(),
          (i) => DayPlan(day: i + 1, places: []),
    );
    selectedDay = 0;
  }

  Future<void> pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDate: DateTime.now(),
    );

    if (date == null) return;

    setState(() {
      if (isStart) {
        startDate = date;
      } else {
        endDate = date;
      }
      if (startDate != null && endDate != null) {
        generateDays();
      }
    });
  }

  Future<void> loadWeather() async {
    weather = await WeatherService.fetchWeather(
      widget.city.lat,
      widget.city.lon,
    );
  }

  Future<void> loadPlaces() async {
    places = await PlaceService.fetchPlaces(
      widget.city.lat,
      widget.city.lon,
    );
    setState(() => loadingPlaces = false);
  }

  Future<void> saveTrip() async {
    final trip = Trip(
      tripName: tripNameController.text,
      cityName: widget.city.name,
      startDate: startDate!,
      endDate: endDate!,
      days: days,
    );

    await TripStorageService.saveTrip(trip);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Trip saved successfully ✈️")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDay = days.isEmpty ? null : days[selectedDay];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: loadingPlaces
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
        slivers: [
          /// 🌆 HERO HEADER
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.city.name),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.city.imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        Image.network(fallbackImage, fit: BoxFit.cover),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// 📄 CONTENT
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🧳 TRIP INFO CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: tripNameController,
                          decoration: const InputDecoration(
                            labelText: "Trip Name",
                            prefixIcon: Icon(Icons.edit),
                            border: InputBorder.none,
                          ),
                        ),
                        const Divider(),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.date_range),
                                onPressed: () => pickDate(true),
                                label: Text(
                                  startDate == null
                                      ? "Start Date"
                                      : startDate!
                                      .toString()
                                      .split(" ")[0],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.event),
                                onPressed: () => pickDate(false),
                                label: Text(
                                  endDate == null
                                      ? "End Date"
                                      : endDate!
                                      .toString()
                                      .split(" ")[0],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// 🚀 CREATE / SAVE TRIP (ABOVE DAYS ✅)
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.card_travel, color: Colors.white),
                      onPressed: tripNameController.text.isEmpty ||
                          startDate == null ||
                          endDate == null
                          ? null
                          : saveTrip,
                      label: const Text(
                        "Create Trip",
                        style: TextStyle(fontSize: 16,color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0FB9B1),
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),

                  if (days.isNotEmpty) ...[
                    const SizedBox(height: 28),

                    /// 🗓 DAY SELECTOR
                    const Text(
                      "Your Trip Days",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 42,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: days.length,
                        itemBuilder: (_, i) {
                          return Padding(
                            padding:
                            const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text("Day ${i + 1}"),
                              selected: selectedDay == i,
                              selectedColor:
                              const Color(0xFF0FB9B1),
                              labelStyle: TextStyle(
                                color: selectedDay == i
                                    ? Colors.white
                                    : Colors.black,
                              ),
                              onSelected: (_) =>
                                  setState(() => selectedDay = i),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// 📍 PLACES
                    const Text(
                      "Add Places to Day ${1}",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...places.map((p) {
                      final added = isPlaceAddedAnywhere(p.name);
                      final addedDayIndex =
                      getDayIndexWherePlaceAdded(p.name);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color:
                              Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.place,
                                color: Color(0xFF0FB9B1)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (added)
                                    Text(
                                      "Added to Day ${addedDayIndex! + 1}",
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                if (added) {
                                  removePlaceFromDay(p.name);
                                } else {
                                  setState(() {
                                    currentDay!.places.add(p.name);
                                  });
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: added
                                    ? Colors.grey.shade200
                                    : const Color(0xFF0FB9B1),
                              ),
                              child: Text(
                                added ? "Added" : "Add",
                                style: TextStyle(
                                  color: added
                                      ? Colors.black
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
