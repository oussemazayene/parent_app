import '../../../core/network/api_client.dart';
import 'models/user_model.dart';

class ProfileRepository {
  final ApiClient _api = ApiClient.instance;

  Future<UserModel> getMe() async {
    final data = await _api.get('/users/me');
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<UserModel> update({
    required String fullName,
    required String email,
    required String phone,
    required String city,
  }) async {
    final data = await _api.patch(
      '/users/me',
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'city': city.trim(),
      },
    );
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }
}
