import '../../../core/network/api_client.dart';
import 'models/child_model.dart';

class ChildrenRepository {
  final ApiClient _api = ApiClient.instance;

  Future<List<ChildModel>> getChildren() async {
    final data = await _api.get('/children') as List;
    return data
        .map((e) => ChildModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<ChildModel> addChild({
    required String name,
    required int age,
    required String school,
    required String grade,
  }) async {
    final data = await _api.post(
      '/children',
      data: {'name': name.trim(), 'age': age, 'school': school.trim(), 'grade': grade.trim()},
    );
    return ChildModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<ChildModel> updateChild({
    required String id,
    required String name,
    required int age,
    required String school,
    required String grade,
  }) async {
    final data = await _api.patch(
      '/children/$id',
      data: {'name': name.trim(), 'age': age, 'school': school.trim(), 'grade': grade.trim()},
    );
    return ChildModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<void> deleteChild(String id) async {
    await _api.delete('/children/$id');
  }
}
