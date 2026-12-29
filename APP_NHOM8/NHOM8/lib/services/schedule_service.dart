// Tho: goi /BarberScheduleApi.
import '../models/appointment_model.dart';
import 'api_client.dart';

class ScheduleService {
  final ApiClient _api = ApiClient();

  Future<List<Appointment>> getToday(int barberId) async {
    final json = await _api.get('/BarberScheduleApi/barber/$barberId');
    return (json as List)
        .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> startCutting(int appointmentId, int barberId) async {
    await _api.put(
      '/BarberScheduleApi/$appointmentId/cutting',
      query: {'barberId': '$barberId'},
    );
  }

  Future<void> finishCutting(int appointmentId, int barberId) async {
    await _api.put(
      '/BarberScheduleApi/$appointmentId/done',
      query: {'barberId': '$barberId'},
    );
  }
}
