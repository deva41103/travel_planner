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
  bool loadingWeather = true;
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
    final result = await WeatherService.fetchWeather(
      widget.city.lat,
      widget.city.lon,
    );
    setState(() {
      weather = result;
      loadingWeather = false;
    });
  }

  Future<void> loadPlaces() async {
    places =
    await PlaceService.fetchPlaces(widget.city.lat, widget.city.lon);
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

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Trip Saved")));
  }

  @override
  Widget build(BuildContext context) {
    final currentDay =
    days.isEmpty ? null : days[selectedDay];

    return Scaffold(
      appBar: AppBar(title: Text(widget.city.name)),
      body: loadingPlaces
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CachedNetworkImage(
            imageUrl: widget.city.imageUrl,
            height: 200,
            fit: BoxFit.cover,
          ),

          const SizedBox(height: 16),

          TextField(
            controller: tripNameController,
            decoration:
            const InputDecoration(labelText: "Trip Name"),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => pickDate(true),
                  child: Text(startDate == null
                      ? "Start Date"
                      : startDate!
                      .toLocal()
                      .toString()
                      .split(" ")[0]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => pickDate(false),
                  child: Text(endDate == null
                      ? "End Date"
                      : endDate!
                      .toLocal()
                      .toString()
                      .split(" ")[0]),
                ),
              ),
            ],
          ),

          if (days.isNotEmpty) ...[
            const SizedBox(height: 16),

            Row(
              children: List.generate(
                days.length,
                    (i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text("Day ${i + 1}"),
                    selected: selectedDay == i,
                    onSelected: (_) =>
                        setState(() => selectedDay = i),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text("Places",
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            ...places.map((p) {
              final added =
              currentDay!.places.contains(p.name);
              return ListTile(
                title: Text(p.name),
                trailing: ElevatedButton(
                  onPressed: added
                      ? null
                      : () {
                    setState(() {
                      currentDay.places.add(p.name);
                    });
                  },
                  child: Text(added ? "Added" : "Add"),
                ),
              );
            }),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: tripNameController.text.isEmpty ||
                  startDate == null ||
                  endDate == null
                  ? null
                  : saveTrip,
              icon: const Icon(Icons.save),
              label: const Text("Save Trip"),
            )
          ]
        ],
      ),
    );
  }
}
