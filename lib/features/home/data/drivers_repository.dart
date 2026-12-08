import '../../../core/network/api_client.dart';
import '../../search/data/models/review_model.dart';
import 'models/driver_model.dart';

class DriversRepository {
  final ApiClient _api = ApiClient.instance;

  /// All filters are optional. [time] is "HH:mm".
  Future<List<DriverModel>> getDrivers({String? city, String? query, String? time}) async {
    final params = <String, dynamic>{
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (time != null) 'time': time,
    };
    final data = await _api.get('/drivers', query: params) as List;
    return data
        .map((e) => DriverModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<ReviewModel>> getReviews(String driverId) async {
    final data = await _api.get('/drivers/$driverId/reviews') as List;
    return data
        .map((e) => ReviewModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<void> addReview(String driverId, {required int rating, required String comment}) async {
    await _api.post(
      '/drivers/$driverId/reviews',
      data: {'rating': rating, 'comment': comment.trim()},
    );
  }
}
