// Nguoi dung dang nhap.

/// Ten vai, giong API.
abstract final class UserRole {
  static const String customer = 'Customer';
  static const String barber = 'Barber';
  static const String cashier = 'Cashier';
}

class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String fullName;
  final String role;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: (json['id'] as num).toInt(),
    fullName: json['fullName'] as String,
    role: json['role'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'role': role,
  };
}
