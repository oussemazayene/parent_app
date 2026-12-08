import '../../../../core/utils/json.dart';

class ReviewModel {
  final String authorName;
  final int rating;
  final String comment;

  const ReviewModel({
    required this.authorName,
    required this.rating,
    required this.comment,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      authorName: asString(json['authorName']),
      rating: asInt(json['rating']).clamp(0, 5).toInt(),
      comment: asString(json['comment']),
    );
  }
}
