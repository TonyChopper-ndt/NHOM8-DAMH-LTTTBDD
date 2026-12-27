// Lich hen.

/// Ten trang thai (giong API) va chu hien len man hinh.
abstract final class AppointmentStatus {
  static const String booked = 'Booked';
  static const String arrived = 'Arrived';
  static const String cutting = 'Cutting';
  static const String done = 'Done';
  static const String paid = 'Paid';
  static const String cancelled = 'Cancelled';

  static String label(String status) => switch (status) {
    booked => 'Đã đặt',
    arrived => 'Đã đến',
    cutting => 'Đang cắt',
    done => 'Cắt xong',
    paid => 'Đã trả tiền',
    cancelled => 'Đã hủy',
    _ => status,
  };
}

class Appointment {
  const Appointment({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.barberId,
    required this.barberName,
    required this.serviceId,
    required this.serviceName,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.hairStyle,
    required this.status,
    this.paymentId,
  });

  final int id;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final int barberId;
  final String barberName;
  final int serviceId;
  final String serviceName;
  final DateTime startTime;
  final DateTime endTime;
  final int price; // dong
  final String? hairStyle;
  final String status; // xem AppointmentStatus
  final int? paymentId; // co khi da tra tien

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: (json['id'] as num).toInt(),
    customerId: (json['customerId'] as num).toInt(),
    customerName: json['customerName'] as String,
    customerPhone: json['customerPhone'] as String,
    barberId: (json['barberId'] as num).toInt(),
    barberName: json['barberName'] as String,
    serviceId: (json['serviceId'] as num).toInt(),
    serviceName: json['serviceName'] as String,
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: DateTime.parse(json['endTime'] as String),
    price: (json['price'] as num).toInt(),
    hairStyle: json['hairStyle'] as String?,
    status: json['status'] as String,
    paymentId: (json['paymentId'] as num?)?.toInt(),
  );
}
