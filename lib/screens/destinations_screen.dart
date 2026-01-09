import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../services/city_services.dart';
import '../models/city_model.dart';
import 'city_details_screen.dart';
import 'city_preview_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final TextEditingController _controller = TextEditingController();

  List<City> searchedCities = [];
  bool loading = false;
  String error = "";

  /// 🌍 DEFAULT CITIES (CURATED IMAGES)
  final List<City> randomCities = [
    City(
      name: "Santorini",
      country: "Greece",
      lat: 36.3932,
      lon: 25.4615,
      imageUrl:
      "https://images.unsplash.com/photo-1505739773434-cbfc89c8e33a?auto=format&fit=crop&w=800&q=80",
    ),
    City(
      name: "Paris",
      country: "France",
      lat: 48.8566,
      lon: 2.3522,
      imageUrl:
      "https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&fit=crop&w=800&q=80",
    ),
    City(
      name: "Bali",
      country: "Indonesia",
      lat: -8.3405,
      lon: 115.0920,
      imageUrl:
      "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=80",
    ),
    City(
      name: "Rome",
      country: "Italy",
      lat: 41.9028,
      lon: 12.4964,
      imageUrl:
      "https://images.unsplash.com/photo-1526481280691-3d3d0b4b1b85?auto=format&fit=crop&w=800&q=80",
    ),
    City(
      name: "Dubai",
      country: "UAE",
      lat: 25.2048,
      lon: 55.2708,
      imageUrl:
      "https://images.unsplash.com/photo-1498496294664-d9372eb521f3?auto=format&fit=crop&w=800&q=80",
    ),
  ];

  /// 🔍 SEARCH CITY
  Future<void> onCitySearch(String text) async {
    if (text.trim().isEmpty) {
      setState(() {
        searchedCities.clear();
        error = "";
      });
      return;
    }

    setState(() {
      loading = true;
      error = "";
    });

    try {
      searchedCities = await CityService.searchCities(text);
    } catch (_) {
      error = "Failed to load cities";
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final displayCities =
    searchedCities.isNotEmpty ? searchedCities : randomCities;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// 🔍 SEARCH BAR
          TextField(
            controller: _controller,
            onChanged: onCitySearch,
            decoration: InputDecoration(
              hintText: "Search city...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (loading) const CircularProgressIndicator(),

          if (error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(error,
                  style: const TextStyle(color: Colors.red)),
            ),

          /// 🏙 CITY CARDS
          Expanded(
            child: ListView.builder(
              itemCount: displayCities.length,
              itemBuilder: (_, index) {
                return CityCard(city: displayCities[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 🧩 CITY CARD
class CityCard extends StatelessWidget {
  final City city;

  const CityCard({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CityPreviewScreen(city: city),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: city.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                height: 220,
                color: Colors.grey.shade300,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => Container(
                height: 220,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image_not_supported, size: 40),
              ),
            ),

            /// GRADIENT
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),

            /// TEXT
            Positioned(
              bottom: 16,
              left: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    city.country,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
