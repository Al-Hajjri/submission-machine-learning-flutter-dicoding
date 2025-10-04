import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:submission/controller/home_controller.dart';
import 'package:submission/controller/result_classification_provider.dart';
import 'package:submission/controller/detail_meal_provider.dart';
import 'package:submission/data/api/meal_api_service.dart';
import 'package:submission/firebase_options.dart';
import 'package:submission/service/firebase_ml_service.dart';
import 'package:submission/service/image_clasification_service.dart';
import 'package:submission/ui/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final mlService = FirebaseMlService();
  final imageClassificationService = ImageClassificationService(mlService);
  await imageClassificationService.initHelper();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeController()),
        Provider(create: (_) => mlService),
        Provider(create: (_) => imageClassificationService),
        Provider(create: (_) => MealApiService()),
        ChangeNotifierProvider(
          create:
              (context) =>
                  ResultClassificationProvider(imageClassificationService),
        ),
        ChangeNotifierProvider(
          create:
              (context) => DetailMealProvider(context.read<MealApiService>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF64B5F6)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
