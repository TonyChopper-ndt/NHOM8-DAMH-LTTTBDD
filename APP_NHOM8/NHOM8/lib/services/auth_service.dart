// Dang nhap, dang ky.
import '../models/user_model.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _api = ApiClient();

  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    try {
      final json = await _api.post('/AuthApi/login', {
        'phone': phone,
        'password': password,
      });
      return UserModel.fromJson(json);
    } on ApiException catch (e) {
      // Dang nhap khong luu gi nen khong can cau "chua ro da luu chua".
      if (e.statusCode == 0) {
        throw const ApiException('Không kết nối được máy chủ.', 0);
      }
      rethrow;
    }
  }

  Future<UserModel> register({
    required String fullName,
    required String phone,
    required String password,
  }) async {
    try {
      final json = await _api.post('/AuthApi/register', {
        'fullName': fullName,
        'phone': phone,
        'password': password,
      });
      return UserModel.fromJson(json);
    } on ApiException catch (e) {
      if (e.statusCode == 0) {
        throw const ApiException(
          'Không kết nối được máy chủ. Chưa rõ đã tạo tài khoản chưa, hãy thử đăng nhập.',
          0,
        );
      }
      rethrow;
    }
  }
}
