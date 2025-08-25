import 'package:realestate/models/user.dart';

class Rating {
  final int id;
  final User user;
  final int propertyId;
  final int stars;
  final String? comment;
  final String createdAt;

  Rating({
    required this.id,
    required this.user,
    required this.propertyId,
    required this.stars,
    this.comment,
    required this.createdAt,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'],
      user: User.fromJson(json['user']),
      propertyId: json['property_id'],
      stars: json['stars'],
      comment: json['comment'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'property_id': propertyId,
      'stars': stars,
      'comment': comment,
      'created_at': createdAt,
    };
  }
}
