import 'package:realestate/models/property.dart';
import 'package:realestate/services/api_service.dart';

class FavoriteService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> addFavorite(int propertyId) async {
    final response = await _apiService.post('/favorites/$propertyId', {});
    return response;
  }

  Future<List<Property>> getFavorites() async {
    final response = await _apiService.get('/favorites');
    if (response['success']) {
      List<dynamic> favoriteData = response['data']['data'];
      return favoriteData.map((json) => Property.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'فشل جلب المفضلة');
    }
  }

  Future<Map<String, dynamic>> deleteFavorite(int propertyId) async {
    final response = await _apiService.delete('/favorites/$propertyId');
    return response;
  }
}
