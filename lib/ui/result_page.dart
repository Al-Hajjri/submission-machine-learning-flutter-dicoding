import 'dart:io';

import 'package:flutter/material.dart';
import 'package:submission/controller/result_classification_provider.dart';
import 'package:provider/provider.dart';
import 'package:submission/static/result_clasification_state.dart';
import 'package:submission/ui/detail_meal_page.dart';

class ResultPage extends StatefulWidget {
  final String imagePath;

  const ResultPage({super.key, required this.imagePath});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ResultClassificationProvider>();

      await provider.classifyImage(widget.imagePath);

      final state = provider.state;
      if (state is ResultClassificationSuccess) {
        final topFood = state.classifications.entries.first.key;
        await provider.fetchNutrition(topFood);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Result Classification"),
        backgroundColor: const Color(0xFF1976D2),
      ),
      body: Consumer<ResultClassificationProvider>(
        builder: (context, provider, child) {
          final state = provider.state;

          if (state is ResultClassificationLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ResultClassificationError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          } else if (state is ResultClassificationSuccess) {
            final classifications = state.classifications;
            final topClassification = classifications.entries.first;
            final topMealName = topClassification.key;
            final confidence = (topClassification.value * 100).toStringAsFixed(
              1,
            );

            final nutrition = state.nutrition;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          topMealName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$confidence%",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64B5F6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child:
                          nutrition == null
                              ? const Center(child: CircularProgressIndicator())
                              : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Nutrition Facts",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildNutritionRow(
                                    "Kalori",
                                    "${nutrition['calories'] ?? '-'} kcal",
                                  ),
                                  _buildNutritionRow(
                                    "Karbohidrat",
                                    "${nutrition['carbs'] ?? '-'} g",
                                  ),
                                  _buildNutritionRow(
                                    "Protein",
                                    "${nutrition['protein'] ?? '-'} g",
                                  ),
                                  _buildNutritionRow(
                                    "Lemak",
                                    "${nutrition['fat'] ?? '-'} g",
                                  ),
                                  _buildNutritionRow(
                                    "Serat",
                                    "${nutrition['fiber'] ?? '-'} g",
                                  ),
                                ],
                              ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => DetailMailPage(
                                mealName: topMealName,
                                imagePath: widget.imagePath,
                              ),
                        ),
                      );
                    },
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Reference",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(widget.imagePath),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: Text(
                                    topMealName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    context.read<ResultClassificationProvider>().reset();
    super.dispose();
  }
}
