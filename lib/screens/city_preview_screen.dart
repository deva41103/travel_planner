import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/city_model.dart';
import '../models/place_model.dart';
import '../models/weather_model.dart';

import '../services/place_service.dart';
import '../services/weather_service.dart';
import 'city_details_screen.dart';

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
      body: CustomScrollView(
        slivers: [
          /// 🖼 IMAGE HEADER
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.city.name),
              background: CachedNetworkImage(
                imageUrl: widget.city.imageUrl,
                fit: BoxFit.cover,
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
                  /// CITY NAME
                  Text(
                    "${widget.city.name}, ${widget.city.country}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// WEATHER
                  const Text(
                    "Climate",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  if (loadingWeather)
                    const CircularProgressIndicator()
                  else if (weather != null)
                    Text(
                      "${weather!.temp.round()}°C · ${weather!.condition}",
                      style: const TextStyle(fontSize: 16),
                    ),

                  const SizedBox(height: 24),

                  /// PLACES
                  const Text(
                    "Top Places to Visit",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  if (loadingPlaces)
                    const CircularProgressIndicator()
                  else
                    Column(
                      children: places.take(5).map((p) {
                        return ListTile(
                          leading: const Icon(Icons.place,
                              color: Colors.orange),
                          title: Text(p.name),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 32),

                  /// CREATE TRIP BUTTON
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
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Create My Trip",
                        style: TextStyle(fontSize: 16),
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
