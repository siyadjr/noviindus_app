import 'package:dio/dio.dart';
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/data/models/category_model.dart';
import 'package:task_noviindus/data/repositories/local_storage_repository.dart';

class CategoriesRepository {
  final ApiService apiService = ApiService();

  Future<List<CategoryModel>> fetchAllCategories() async {
 

    try {
      // No token required for category_list API as per document
      final response = await apiService.get('category_list');

      // Access response.data and ensure it's a Map with 'categories' key
      final data = response.data;
      if (data is Map<String, dynamic> && data['categories'] != null) {
        final categoriesJson = data['categories'] as List<dynamic>;
        return categoriesJson
            .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Invalid API response format: No categories found');
      }
    } on DioException catch (e) {
      // Handle specific Dio errors (e.g., network issues, 404, 500)
      throw Exception('Failed to load categories: ${e.message}');
    } catch (e) {
      // Handle other unexpected errors
      throw Exception('Failed to load categories: $e');
    }
  }
}