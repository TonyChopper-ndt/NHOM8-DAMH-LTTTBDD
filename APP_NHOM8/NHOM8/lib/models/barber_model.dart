// Tho cat toc.
class Barber {
  const Barber({this.id = 0, required this.fullName, required this.phone});

  final int id;
  final String fullName;
  final String phone;

  factory Barber.fromJson(Map<String, dynamic> json) => Barber(
    id: (json['id'] as num).toInt(),
    fullName: json['fullName'] as String,
    phone: json['phone'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
  };
}
