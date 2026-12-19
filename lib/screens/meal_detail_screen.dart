import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import '../services/meal_api.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool isRandom;

  const MealDetailScreen({super.key, this.mealId, this.isRandom = false});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _mealApi = MealApi();
  late Future<MealDetail> _mealFuture;

  @override
  void initState () {
    super.initState();
    _mealFuture = widget.isRandom ? _mealApi.fetchRandomMeal() : _mealApi.fetchMealDetail(widget.mealId!);
  }

  Future<void> _launchYoutube (String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Не може да се отвори Youtube линкот"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isRandom ? "Рандом рецепт на денот" : "Рецепт")
      ),
      body: FutureBuilder<MealDetail> (
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Грешка: ${snapshot.error}"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("Нема податоци за рецептот"));
          }
          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    meal.thumbnail,
                    width: double.infinity,
                    height: 240,
                    fit: BoxFit.cover
                  )
                ),
                const SizedBox(height: 16),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold
                  )
                ),
                if (meal.category.isNotEmpty || meal.area.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "${meal.category} * ${meal.area}",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      )
                    )
                  ),
                const SizedBox(height: 16),
                if (meal.youtubeUrl.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => _launchYoutube(meal.youtubeUrl),
                      icon: const Icon(Icons.play_circle_fill),
                      label: const Text("Погледни видео на Youtube"),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                const Text(
                  "Состојќи",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...meal.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 18, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: const TextStyle(fontSize: 15),
                            )
                          )
                        ],
                      )
                    )
                ),
                const SizedBox(height: 20),
                const Text(
                  "Инструкции за подготовка",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                  )
                ),
                const SizedBox(height: 8),
                Text(
                  meal.instructions,
                  style: const TextStyle(fontSize: 15, height: 1.5)
                )
              ]
            )
          );
        }
      )
    );
  }
}
