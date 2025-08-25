import 'package:realestate/models/category.dart';
import 'package:realestate/services/api_service.dart';

import '../models/property.dart';

class CategoryService {
  final ApiService _apiService = ApiService();

  Future<List<Category>> getAllCategories() async {
    final response = await _apiService.get('/categories');
    if (response['success']) {
      List<dynamic> categoryData = response['data']['data'];
      return categoryData.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'فشل جلب الفئات');
    }
  }

  Future<List<Property>> getPropertiesByCategory(int categoryId) async {
    print("DEBUG: Requesting properties for category ID: $categoryId");
    final response = await _apiService.get(
      '/properties?category_id=$categoryId',
    );

    if (response['success'] &&
        response['data'] != null &&
        response['data']['data'] is List) {
      final List<dynamic> propertiesJson = response['data']['data'];

      if (propertiesJson.isNotEmpty) {
        return propertiesJson.map((json) => Property.fromJson(json)).toList();
      } else {
        return [];
      }
    } else {
      throw Exception(
        'Failed to load properties or data is not in expected format for category ID: $categoryId',
      );
    }
  }

  Future<Category> getCategoryById(int id) async {
    final response = await _apiService.get('/categories/$id');
    if (response['success']) {
      return Category.fromJson(response['data']['data']);
    } else {
      throw Exception(response['message'] ?? 'فشل جلب الفئة');
    }
  }
}
