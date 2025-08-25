import 'package:realestate/models/rating.dart';
import 'package:realestate/services/api_service.dart';

class RatingService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> createRating(
    int propertyId,
    int stars, {
    String? comment,
  }) async {
    final body = {
      'stars': stars,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    };
    final response = await _apiService.post(
      '/properties/$propertyId/ratings',
      body,
    );
    return response;
  }

  Future<List<Rating>> getPropertyRatings(int propertyId) async {
    final response = await _apiService.get('/properties/$propertyId/ratings');
    if (response['success']) {
      List<dynamic> ratingData = response['data']['data'];
      return ratingData.map((json) => Rating.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'فشل جلب التقييمات');
    }
  }

  Future<Map<String, dynamic>> updateRating(
    int ratingId,
    int stars, {
    String? comment,
  }) async {
    final body = {
      'stars': stars,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    };
    final response = await _apiService.put('/ratings/$ratingId', body);
    return response;
  }

  Future<Map<String, dynamic>> deleteRating(int ratingId) async {
    final response = await _apiService.delete('/ratings/$ratingId');
    return response;
  }

  Future<Rating> getRatingById(int ratingId) async {
    final response = await _apiService.get('/ratings/$ratingId');
    if (response['success']) {
      return Rating.fromJson(response['data']['data']);
    } else {
      throw Exception(response['message'] ?? 'فشل جلب التقييم');
    }
  }
}
