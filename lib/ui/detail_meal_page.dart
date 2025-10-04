import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:submission/controller/detail_meal_provider.dart';
import 'package:submission/static/detail_meal_state.dart';

class DetailMailPage extends StatefulWidget {
  final String mealName;
  final String imagePath;

  const DetailMailPage({
    super.key,
    required this.mealName,
    required this.imagePath,
  });

  @override
  State<DetailMailPage> createState() => _DetailMailPageState();
}

class _DetailMailPageState extends State<DetailMailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetailMealProvider>().fetchMeals(widget.mealName.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DetailMealProvider>(
      builder: (context, provider, _) {
        final state = provider.state;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.mealName),
            backgroundColor: const Color(0xFF1976D2),
          ),
          body: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(DetailMealState state) {
    if (state is DetailLoadingState) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is DetailErrorState) {
      return Center(
        child: Text(
          state.error,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    if (state is DetailLoadedState) {
      final meal = state.detail;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
                height: 250,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              meal.strMeal,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              "Bahan & Takaran:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...List.generate(meal.ingredients.length, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  "• ${meal.ingredients[index]} - ${meal.measures[index]}",
                  style: const TextStyle(fontSize: 16),
                ),
              );
            }),
            const SizedBox(height: 16),
            const Text(
              "Langkah Pembuatan:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              meal.strInstructions ?? "-",
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 16),
            if (meal.strMealThumb != null && meal.strMealThumb!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Referensi Gambar:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      meal.strMealThumb!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 250,
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    return const Center(
      child: Text("Belum ada data makanan.", style: TextStyle(fontSize: 16)),
    );
  }
}
