import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../services/city_services.dart';
import 'city_preview_screen.dart';

const fallbackImage =
    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee";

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

  /// 🌍 CURATED DESTINATIONS
  final List<City> featuredCities = [
    City(
      name: "Santorini",
      country: "Greece",
      lat: 36.3932,
      lon: 25.4615,
      imageUrl:
      "https://images.unsplash.com/photo-1505739773434-cbfc89c8e33a",
    ),
    City(
      name: "Machu Picchu",
      country: "Peru",
      lat: -13.1631,
      lon: -72.5450,
      imageUrl:
      "https://images.unsplash.com/photo-1501785888041-af3ef285b470",
    ),
    City(
      name: "Tokyo",
      country: "Japan",
      lat: 35.6762,
      lon: 139.6503,
      imageUrl:
      "https://images.unsplash.com/photo-1549692520-acc6669e2f0c",
    ),
  ];

  final List<City> allCities = [
    City(
      name: "Paris",
      country: "France",
      lat: 48.8566,
      lon: 2.3522,
      imageUrl:
      "https://images.unsplash.com/photo-1502602898657-3e91760cbb34",
    ),
    City(
      name: "Bali",
      country: "Indonesia",
      lat: -8.3405,
      lon: 115.0920,
      imageUrl:
      "https://images.unsplash.com/photo-1507525428034-b723cf961d3e",
    ),
    City(
      name: "Rome",
      country: "Italy",
      lat: 41.9028,
      lon: 12.4964,
      imageUrl:
      "https://images.unsplash.com/photo-1526481280691-3d3d0b4b1b85",
    ),
    City(
      name: "Dubai",
      country: "UAE",
      lat: 25.2048,
      lon: 55.2708,
      imageUrl:
      "https://images.unsplash.com/photo-1498496294664-d9372eb521f3",
    ),
    City(
      name: "London",
      country: "UK",
      lat: 51.5074,
      lon: -0.1278,
      imageUrl:
      "https://images.unsplash.com/photo-1469474968028-56623f02e42e",
    ),
    City(
      name: "New York",
      country: "USA",
      lat: 40.7128,
      lon: -74.0060,
      imageUrl:
      "https://images.unsplash.com/photo-1549921296-3a6b3a2f94c8",
    ),
  ];

  /// 🔍 SEARCH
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
    final showSearchResults = searchedCities.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔍 SEARCH
            TextField(
              controller: _controller,
              onChanged: onCitySearch,
              decoration: InputDecoration(
                hintText: "Search destinations",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (loading)
              const Center(child: CircularProgressIndicator()),

            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8),
                child:
                Text(error, style: const TextStyle(color: Colors.red)),
              ),

            /// 🔎 SEARCH RESULTS
            if (showSearchResults) ...[
              const Text(
                "Search Results",
                style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...searchedCities.map((c) => CityListCard(city: c)),
            ] else ...[
              /// ⭐ FEATURED
              const Text(
                "Featured Destinations",
                style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: featuredCities
                      .map((c) => FeaturedCityCard(city: c))
                      .toList(),
                ),
              ),

              const SizedBox(height: 28),

              /// 🌍 ALL DESTINATIONS
              const Text(
                "Browse Destinations",
                style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ...allCities.map((c) => CityListCard(city: c)),
            ],
          ],
        ),
      ),
    );
  }
}

/// ⭐ FEATURED CARD
class FeaturedCityCard extends StatelessWidget {
  final City city;

  const FeaturedCityCard({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CityPreviewScreen(city: city),
          ),
        );
      },
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: city.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: Colors.grey.shade300,
              ),
              errorWidget: (_, __, ___) => Image.network(
                fallbackImage,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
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

/// 📍 LIST CARD
class CityListCard extends StatelessWidget {
  final City city;

  const CityListCard({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CityPreviewScreen(city: city),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
              const BorderRadius.horizontal(left: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: city.imageUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: Colors.grey.shade300,
                ),
                errorWidget: (_, __, ___) => Image.network(
                  fallbackImage,
                  fit: BoxFit.cover,
                  width: 100,
                  height: 100,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      city.country,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.arrow_forward_ios, size: 14),
            ),
          ],
        ),
      ),
    );
  }
}
