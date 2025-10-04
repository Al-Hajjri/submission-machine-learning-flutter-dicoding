import 'package:google_generative_ai/google_generative_ai.dart';

import 'dart:convert';

class GeminiService {
  final GenerativeModel model = GenerativeModel(
    model: 'gemini-2.0-flash',
    apiKey: "",
    systemInstruction: Content.system(
      'Saya adalah mesin yang mampu mengidentifikasi nutrisi atau kandungan gizi pada makanan layaknya uji laboratorium makanan. '
      'Hal yang bisa diidentifikasi adalah kalori, karbohidrat, lemak, serat, dan protein pada makanan. '
      'Satuan dari indikator tersebut berupa gram.',
    ),
    generationConfig: GenerationConfig(
      temperature: 0,
      responseMimeType: 'application/json',
      responseSchema: Schema(
        SchemaType.object,
        requiredProperties: ["nutrition"],
        properties: {
          "nutrition": Schema(
            SchemaType.object,
            properties: {
              "calories": Schema(SchemaType.integer),
              "carbs": Schema(SchemaType.integer),
              "protein": Schema(SchemaType.integer),
              "fat": Schema(SchemaType.integer),
              "fiber": Schema(SchemaType.integer),
            },
          ),
        },
      ),
    ),
  );

  Future<Map<String, dynamic>> getNutrition(String foodName) async {
    try {
      final prompt = "Berikan informasi nutrisi untuk makanan $foodName.";
      final response = await model.generateContent([Content.text(prompt)]);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception("Gagal mendapatkan data nutrisi.");
      }

      final jsonResponse = json.decode(response.text!);
      return jsonResponse["nutrition"];
    } catch (e) {
      throw Exception("Gagal mengambil data nutrisi: $e");
    }
  }
}
