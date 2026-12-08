import '../../../core/network/api_client.dart';
import '../../../core/storage/session_storage.dart';
import '../../profile/data/models/user_model.dart';

class AuthRepository {
  final ApiClient _api = ApiClient.instance;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    return _saveSession(data);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/register',
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'password': password,
      },
    );
    return _saveSession(data);
  }

  Future<void> logout() => SessionStorage.instance.clear();

  Future<UserModel> _saveSession(dynamic data) async {
    await SessionStorage.instance.saveToken(data['accessToken'] as String);
    return UserModel.fromJson((data['user'] as Map).cast<String, dynamic>());
  }
}
