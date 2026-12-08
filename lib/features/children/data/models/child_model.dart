import '../../../../core/utils/json.dart';

class ChildModel {
  final String id;
  final String name;
  final int age;
  final String school;
  final String grade;

  const ChildModel({
    required this.id,
    required this.name,
    required this.age,
    required this.school,
    required this.grade,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: asString(json['id']),
      name: asString(json['name']),
      age: asInt(json['age']),
      school: asString(json['school']),
      grade: asString(json['grade']),
    );
  }
}
