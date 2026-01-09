// import 'package:flutter/material.dart';
// import '../models/trip_model.dart';
// import '../services/trip_storage_service.dart';
//
// class SavedTripsScreen extends StatefulWidget {
//   const SavedTripsScreen({super.key});
//
//   @override
//   State<SavedTripsScreen> createState() => _SavedTripsScreenState();
// }
//
// class _SavedTripsScreenState extends State<SavedTripsScreen> {
//   List<Trip> trips = [];
//   bool loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     loadTrips();
//   }
//
//   Future<void> loadTrips() async {
//     final data = await TripStorageService.getTrips();
//     setState(() {
//       trips = data;
//       loading = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Saved Trips")),
//       body: loading
//           ? const Center(child: CircularProgressIndicator())
//           : trips.isEmpty
//           ? const Center(child: Text("No saved trips"))
//           : ListView.builder(
//         itemCount: trips.length,
//         itemBuilder: (_, index) {
//           final trip = trips[index];
//           return Card(
//             margin: const EdgeInsets.all(12),
//             child: ListTile(
//               title: Text(trip.cityName),
//               subtitle: Text(
//                 trip.places.join(", "),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
