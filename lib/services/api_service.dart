import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal_model.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Meal>> getMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/filter.php?c=$category'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];

      // Fetch semua detail PARALEL sekaligus
      final futures = meals.map((meal) => getMealDetail(meal['idMeal']));
      final results = await Future.wait(futures);

      return results.whereType<Meal>().toList();
    }
    throw Exception('Failed to load meals');
  }

  static Future<Meal?> getMealDetail(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/lookup.php?i=$id'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];
      if (meals.isNotEmpty) {
        return Meal.fromJson(meals[0]);
      }
    }
    return null;
  }
}