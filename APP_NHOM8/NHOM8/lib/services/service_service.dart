// Dich vu: goi /ServiceApi.
import '../models/service_model.dart';
import 'api_client.dart';

class ServiceService {
  final ApiClient _api = ApiClient();

  Future<List<ServiceModel>> getServices({String? search, String? sort}) async {
    // Chi gui search, sort khi co chu.
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (sort != null && sort.isNotEmpty) query['sort'] = sort;
    final json = await _api.get('/ServiceApi', query: query);
    return (json as List).map((e) => ServiceModel.fromJson(e)).toList();
  }

  Future<ServiceModel> getServiceById(int id) async {
    final json = await _api.get('/ServiceApi/$id');
    return ServiceModel.fromJson(json);
  }

  Future<ServiceModel> addService(ServiceModel service) async {
    final json = await _api.post('/ServiceApi', service.toJson());
    return ServiceModel.fromJson(json);
  }

  Future<void> updateService(ServiceModel service) async {
    await _api.put('/ServiceApi/${service.id}', body: service.toJson());
  }

  Future<void> deleteService(int id) async {
    await _api.delete('/ServiceApi/$id');
  }
}
