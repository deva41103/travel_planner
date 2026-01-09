import 'day_plan_model.dart';

class Trip {
  final String tripName;
  final String cityName;
  final DateTime startDate;
  final DateTime endDate;
  final List<DayPlan> days;

  Trip({
    required this.tripName,
    required this.cityName,
    required this.startDate,
    required this.endDate,
    required this.days,
  });

  Map<String, dynamic> toJson() => {
    "tripName": tripName,
    "cityName": cityName,
    "startDate": startDate.toIso8601String(),
    "endDate": endDate.toIso8601String(),
    "days": days.map((d) => d.toJson()).toList(),
  };

  factory Trip.fromJson(Map<String, dynamic> json) {
    /// 🔥 BACKWARD COMPATIBILITY
    if (json["days"] == null && json["places"] != null) {
      return Trip(
        tripName: json["city"] ?? "My Trip",
        cityName: json["city"] ?? "",
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        days: [
          DayPlan(
            day: 1,
            places: List<String>.from(json["places"]),
          ),
        ],
      );
    }

    return Trip(
      tripName: json["tripName"] ?? "My Trip",
      cityName: json["cityName"] ?? "",
      startDate: DateTime.parse(json["startDate"]),
      endDate: DateTime.parse(json["endDate"]),
      days: (json["days"] as List)
          .map((e) => DayPlan.fromJson(e))
          .toList(),
    );
  }
}
