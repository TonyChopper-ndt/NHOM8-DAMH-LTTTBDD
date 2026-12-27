// Dat lich va xem lich cua khach: goi /AppointmentApi.
import '../models/appointment_model.dart';
import '../models/slot_model.dart';
import 'api_client.dart';

class AppointmentService {
  final ApiClient _api = ApiClient();

  /// 24 khung gio cua mot ngay, khung nao con trong thi available = true.
  Future<List<Slot>> getSlots({
    required int barberId,
    required int serviceId,
    required DateTime date,
  }) async {
    final json = await _api.get(
      '/AppointmentApi/slots',
      query: {
        'barberId': '$barberId',
        'serviceId': '$serviceId',
        'date': _date(date),
      },
    );
    return (json as List).map((e) => Slot.fromJson(e)).toList();
  }

  Future<Appointment> book({
    required int customerId,
    required int barberId,
    required int serviceId,
    required DateTime startTime,
    String? hairStyle,
  }) async {
    final json = await _api.post('/AppointmentApi', {
      'customerId': customerId,
      'barberId': barberId,
      'serviceId': serviceId,
      // Gio tren dong ho tiem, khong kem mui gio.
      'startTime':
          '${_date(startTime)}T${_two(startTime.hour)}:${_two(startTime.minute)}:00',
      'hairStyle': hairStyle,
    });
    return Appointment.fromJson(json);
  }

  /// Lich cua mot khach, moi nhat truoc.
  Future<List<Appointment>> getByCustomer(int customerId) async {
    final json = await _api.get('/AppointmentApi/customer/$customerId');
    return (json as List).map((e) => Appointment.fromJson(e)).toList();
  }

  Future<void> cancel(int appointmentId, int customerId) async {
    await _api.put(
      '/AppointmentApi/$appointmentId/cancel',
      query: {'customerId': '$customerId'},
    );
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// yyyy-MM-dd
  static String _date(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
}
