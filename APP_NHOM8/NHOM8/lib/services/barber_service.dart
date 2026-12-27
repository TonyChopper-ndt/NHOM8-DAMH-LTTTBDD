// Tho cat toc: goi /BarberApi.
import '../models/barber_model.dart';
import 'api_client.dart';

class BarberService {
  final ApiClient _api = ApiClient();

  Future<List<Barber>> getBarbers({String? search, String? sort}) async {
    // Chi gui search, sort khi co chu.
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (sort != null && sort.isNotEmpty) query['sort'] = sort;
    final json = await _api.get('/BarberApi', query: query);
    return (json as List).map((e) => Barber.fromJson(e)).toList();
  }

  Future<Barber> getBarberById(int id) async {
    final json = await _api.get('/BarberApi/$id');
    return Barber.fromJson(json);
  }

  Future<Barber> addBarber({
    required String fullName,
    required String phone,
    required String password,
  }) async {
    final json = await _api.post('/BarberApi', {
      'fullName': fullName,
      'phone': phone,
      'password': password,
    });
    return Barber.fromJson(json);
  }

  Future<void> updateBarber(
    int id, {
    required String fullName,
    required String phone,
    String? password,
  }) async {
    // password = null thi API giu mat khau cu.
    await _api.put(
      '/BarberApi/$id',
      body: {'fullName': fullName, 'phone': phone, 'password': password},
    );
  }

  Future<void> deleteBarber(int id) async {
    await _api.delete('/BarberApi/$id');
  }
}
