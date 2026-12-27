// Tho: goi /BarberScheduleApi.
// ignore_for_file: unused_field, unused_import
import '../models/appointment_model.dart';
import 'api_client.dart';

class ScheduleService {
  final ApiClient _api = ApiClient();

  Future<List<Appointment>> getToday(int barberId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<void> startCutting(int appointmentId, int barberId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<void> finishCutting(int appointmentId, int barberId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }
}
