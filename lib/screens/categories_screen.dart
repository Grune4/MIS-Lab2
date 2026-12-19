import 'package:flutter/material.dart';
import 'package:lab2/widgets/category_card.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';
import 'meals_by_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApi _mealApi = MealApi();
  final TextEditingController _searchController = TextEditingController();

  List<Category> _allCategories = [];
  List<Category> _filteredCategories = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState () {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories () async {
    try {
      final categories = await _mealApi.fetchCategories();
      setState(() {
        _allCategories = categories;
        _filteredCategories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterCategories (String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredCategories = _allCategories.where((category) {
        return category.name.toLowerCase().contains(lowerQuery) ||
        category.description.toLowerCase().contains(lowerQuery);
      }).toList();
    });
  }

  void _openRandomRecipe () {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MealDetailScreen(isRandom: true)));
  }

  @override
  void dispose () {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold (
      appBar: AppBar(
        title: const Text("Категории на рецепти"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: "Рандом рецепт на денот",
            onPressed: _openRandomRecipe
          )
        ]
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCategories,
              decoration: InputDecoration(
                hintText: "Пребарај категорија...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _filterCategories('');
                  }
                ) : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                )
              )
            )
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : _filteredCategories.isEmpty
                ? const Center(
              child: Text("Нема пронајдени категории."),
            )
                : ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              itemCount: _filteredCategories.length,
              itemBuilder: (context, index) {
                final category = _filteredCategories[index];
                return CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealsByCategoryScreen(
                          categoryName: category.name,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ]
      )
    );
  }
}
