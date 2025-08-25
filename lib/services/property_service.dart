import 'package:realestate/models/property.dart';
import 'package:realestate/services/api_service.dart';

class PropertyService {
  final ApiService _apiService = ApiService();

  Future<List<Property>> getAllProperties() async {
    final response = await _apiService.get('/properties');
    if (response['success']) {
      List<dynamic> propertyData = response['data']['data'];
      return propertyData.map((json) => Property.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'فشل جلب العقارات');
    }
  }

  Future<Property> getPropertyById(int id) async {
    final response = await _apiService.get('/properties/$id');
    if (response['success']) {
      return Property.fromJson(response['data']['data']);
    } else {
      throw Exception(response['message'] ?? 'فشل جلب تفاصيل العقار');
    }
  }
}
