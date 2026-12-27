// Thu ngan: goi /CashierApi.
// ignore_for_file: unused_field, unused_import
import '../models/appointment_model.dart';
import '../models/invoice_model.dart';
import '../models/revenue_model.dart';
import 'api_client.dart';

class CashierService {
  final ApiClient _api = ApiClient();

  Future<List<Appointment>> getAppointments({DateTime? date}) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<void> confirmArrived(int appointmentId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<Invoice> pay({
    required int appointmentId,
    required int cashierId,
  }) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<Invoice> getInvoice(int paymentId) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }

  Future<Revenue> getRevenue({DateTime? date}) async {
    throw const ApiException('Chức năng chưa làm.', 501);
  }
}
