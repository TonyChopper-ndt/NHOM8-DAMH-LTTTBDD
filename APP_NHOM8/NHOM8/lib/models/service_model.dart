// Dich vu cat toc.
class ServiceModel {
  const ServiceModel({
    this.id = 0,
    required this.name,
    required this.price,
    required this.durationMinutes,
    this.description,
  });

  final int id;
  final String name;
  final int price; // dong
  final int durationMinutes;
  final String? description;

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    price: (json['price'] as num).toInt(),
    durationMinutes: (json['durationMinutes'] as num).toInt(),
    description: json['description'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'durationMinutes': durationMinutes,
    'description': description,
  };
}
