class DayPlan {
  final int day;
  final List<String> places;

  DayPlan({
    required this.day,
    required this.places,
  });

  Map<String, dynamic> toJson() => {
    "day": day,
    "places": places,
  };

  factory DayPlan.fromJson(Map<String, dynamic> json) {
    return DayPlan(
      day: json["day"],
      places: List<String>.from(json["places"] ?? []),
    );
  }
}
