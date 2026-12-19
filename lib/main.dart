import 'package:flutter/material.dart';
import 'screens/categories_screen.dart';

void voidMain() {
  runApp(const RecipesApp());
}

void main() => voidMain();

class RecipesApp extends StatelessWidget {
  const RecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Рецепти",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const CategoriesScreen(),
    );
  }
}
