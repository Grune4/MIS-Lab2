import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../services/meal_api.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  final String categoryName;

  const MealsByCategoryScreen({super.key, required this.categoryName});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  final MealApi _mealApi = MealApi();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<MealSummary> _initialMeals = [];
  List<MealSummary> _displayedMeals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState () {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals () async {
    try {
      final meals = await _mealApi.fetchMealsByCategory(widget.categoryName);
      setState(() {
        _initialMeals = meals;
        _displayedMeals = meals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged (String query) {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        setState(() {
          _displayedMeals = _initialMeals;
          _errorMessage = null;
        });
        return;
      }
      setState(() => _isLoading = true);
      try {
        final results = await _mealApi.searchMealsInCategory(trimmed, widget.categoryName);
        setState(() {
          _displayedMeals = results;
          _isLoading = false;
          _errorMessage = null;
        });
      } catch (e) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose () {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName)
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Пребарај јадење во ${widget.categoryName}...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  }
                ) : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)
                )
              )
            )
          ),
          Expanded(
            child: _isLoading ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null ? Center(child: Text(_errorMessage!))
                : _displayedMeals.isEmpty ? const Center(child: Text("Нема пронајдени јадења"))
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.82,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _displayedMeals.length,
              itemBuilder: (context, index) {
                final meal = _displayedMeals[index];
                return MealGridItem(
                  meal: meal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(mealId: meal.id)
                      )
                    );
                  }
                );
              }
            )
          )
        ],
      )
    );
  }
}
