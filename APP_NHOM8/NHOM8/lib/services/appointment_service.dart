// Dat lich va xem lich cua khach.
// ignore_for_file: unused_field
import '../models/appointment_model.dart';
import '../models/slot_model.dart';
import 'api_client.dart';

class AppointmentService {
  final ApiClient _api = ApiClient();

  Future<List<Slot>> getSlots({
    required int barberId,
    required int serviceId,
    required DateTime date,
  }) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<Appointment> book({
    required int customerId,
    required int barberId,
    required int serviceId,
    required DateTime startTime,
    String? hairStyle,
  }) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<List<Appointment>> getByCustomer(int customerId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<void> cancel(int appointmentId, int customerId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }
}
