import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';

class MealApi {
  static const String _baseUrl = "https://www.themealdb.com/api/json/v1/1";

  Future<List<Category>> fetchCategories () async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List categoriesJson = data['categories'] ?? [];
      return categoriesJson.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception('Fail');
    }
  }

  Future<List<MealSummary>> fetchMealsByCategory (String category) async {
    final response = await http.get(Uri.parse('$_baseUrl/filter.php?c=${Uri.encodeComponent(category)}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List? mealsJson = data['meals'];
      if (mealsJson == null) {
        return [];
      }
      return mealsJson.map((e) => MealSummary.fromJson(e)).toList();
    } else {
      throw Exception('Fail');
    }
  }

  Future <List<MealSummary>> searchMealsInCategory (String query, String category) async {
    final response = await http.get(Uri.parse('$_baseUrl/search.php?s=${Uri.encodeQueryComponent(query)}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List? mealsJson = data['meals'];
      if (mealsJson == null) {
        return [];
      }
      return mealsJson.where((e) => (e['strCategory'] ?? '').toString().toLowerCase() == category.toLowerCase()).map((e) => MealSummary.fromJson(e)).toList();
    } else {
      throw Exception('Fail');
    }
  }

  Future<MealDetail> fetchMealDetail (String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/lookup.php?i=${Uri.encodeComponent(id)}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List? mealsJson = data['meals'];
      if (mealsJson != null && mealsJson.isNotEmpty) {
        return MealDetail.fromJson(mealsJson.first);
      } else {
        throw Exception('Meal not found');
      }
    } else {
      throw Exception('Fail');
    }
  }
  
  Future<MealDetail> fetchRandomMeal () async {
    final response = await http.get(Uri.parse('$_baseUrl/random.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List? mealsJson = data['meals'];
      if (mealsJson != null && mealsJson.isNotEmpty) {
        return MealDetail.fromJson(mealsJson.first);
      } else {
        throw Exception ('Random meal not found');
      }
    } else {
      throw Exception('Fail');
    }
  }
}