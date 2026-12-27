// Mot khung gio 30 phut khi dat lich.
class Slot {
  const Slot({required this.startTime, required this.available});

  final DateTime startTime;
  final bool available;

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
    startTime: DateTime.parse(json['startTime'] as String),
    available: json['available'] as bool,
  );
}
