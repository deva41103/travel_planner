import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/city_model.dart';
import '../models/place_model.dart';
import '../models/weather_model.dart';

import '../services/place_service.dart';
import '../services/weather_service.dart';
import 'city_details_screen.dart';

const fallbackImage =
    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee";

class CityPreviewScreen extends StatefulWidget {
  final City city;
  const CityPreviewScreen({super.key, required this.city});

  @override
  State<CityPreviewScreen> createState() => _CityPreviewScreenState();
}

class _CityPreviewScreenState extends State<CityPreviewScreen> {
  List<Place> places = [];
  Weather? weather;

  bool loadingPlaces = true;
  bool loadingWeather = true;

  @override
  void initState() {
    super.initState();
    loadPlaces();
    loadWeather();
  }

  Future<void> loadPlaces() async {
    places = await PlaceService.fetchPlaces(
      widget.city.lat,
      widget.city.lon,
    );
    setState(() => loadingPlaces = false);
  }

  Future<void> loadWeather() async {
    weather = await WeatherService.fetchWeather(
      widget.city.lat,
      widget.city.lon,
    );
    setState(() => loadingWeather = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          /// 🖼 HERO IMAGE HEADER (WITH FALLBACK)
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.city.name),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.city.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Image.network(
                      fallbackImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.1),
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
                  /// 📍 CITY NAME
                  Text(
                    "${widget.city.name}, ${widget.city.country}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🌦 WEATHER CARD
                  const Text(
                    "Climate Overview 🌤",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (loadingWeather)
                    const Center(child: CircularProgressIndicator())
                  else if (weather != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4FACFE),
                            Color(0xFF00F2FE),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          WeatherInfo(
                            icon: Icons.thermostat,
                            label: "Temp",
                            value: "${weather!.temp.round()}°C",
                          ),
                          WeatherInfo(
                            icon: Icons.cloud,
                            label: "Condition",
                            value: weather!.condition,
                          ),
                          WeatherInfo(
                            icon: Icons.water_drop,
                            label: "Humidity",
                            value: "${weather!.humidity}%",
                          ),
                          WeatherInfo(
                            icon: Icons.air,
                            label: "Wind",
                            value: "${weather!.windSpeed} m/s",
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 28),

                  /// 🏛 TOP PLACES
                  const Text(
                    "Top Places to Visit 🏛",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (loadingPlaces)
                    const Center(child: CircularProgressIndicator())
                  else if (places.isEmpty)
                    const Text("No popular places found.")
                  else
                    Column(
                      children: places.take(5).map((p) {
                        return PlaceCard(place: p);
                      }).toList(),
                    ),

                  const SizedBox(height: 32),

                  /// 🚀 CREATE TRIP BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CityDetailsScreen(city: widget.city),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF0FB9B1),
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Create My Trip ✈️",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🌦 WEATHER INFO ITEM
class WeatherInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const WeatherInfo({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// 🏛 PLACE CARD
class PlaceCard extends StatelessWidget {
  final Place place;

  const PlaceCard({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const Icon(Icons.place, color: Color(0xFF0FB9B1)),
        title: Text(place.name),
      ),
    );
  }
}
