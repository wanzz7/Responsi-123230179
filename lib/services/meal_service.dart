import 'dart:convert';
import 'package:http/http.dart' as http;

class MealService {
  static Future<List<dynamic>> getMeals(String category) async {
    final url =
        Uri.parse('https://www.themealdb.com/api/json/v1/1/filter.php?c=$category');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Failed to load meals');
    }
  }

  static Future<Map<String, dynamic>> getMealDetail(String id) async {
    final url =
        Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'][0];
    } else {
      throw Exception('Failed to load detail');
    }
  }
}