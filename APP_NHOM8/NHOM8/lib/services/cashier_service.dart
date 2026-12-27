// Thu ngan: goi /CashierApi.
import '../models/appointment_model.dart';
import '../models/invoice_model.dart';
import '../models/revenue_model.dart';
import 'api_client.dart';

class CashierService {
  final ApiClient _api = ApiClient();

  Future<List<Appointment>> getAppointments({DateTime? date}) async {
    // API can ngay dang 2026-12-28. Khong gui thi API lay hom nay.
    final query = date == null
        ? null
        : {'date': date.toIso8601String().substring(0, 10)};
    final json = await _api.get('/CashierApi/appointments', query: query);
    return (json as List).map((e) => Appointment.fromJson(e)).toList();
  }

  Future<void> confirmArrived(int appointmentId) async {
    await _api.put('/CashierApi/appointments/$appointmentId/arrive');
  }

  Future<Invoice> pay({
    required int appointmentId,
    required int cashierId,
  }) async {
    final json = await _api.post('/CashierApi/payments', {
      'appointmentId': appointmentId,
      'cashierId': cashierId,
    });
    return Invoice.fromJson(json);
  }

  Future<Invoice> getInvoice(int paymentId) async {
    final json = await _api.get('/CashierApi/payments/$paymentId');
    return Invoice.fromJson(json);
  }

  Future<Revenue> getRevenue({DateTime? date}) async {
    final query = date == null
        ? null
        : {'date': date.toIso8601String().substring(0, 10)};
    final json = await _api.get('/CashierApi/revenue', query: query);
    return Revenue.fromJson(json);
  }
}
