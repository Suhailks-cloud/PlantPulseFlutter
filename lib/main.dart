import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'src/app.dart';
import 'src/core/local/hive_service.dart';
import 'src/features/plants/data/plants_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The app can still run; OTP email will show a friendly configuration error.
  }

  // Init Hive
  await HiveService.init();

  // Seed Plants Library
  await PlantsRepositoryImpl().seedIfNeeded();

  runApp(const ProviderScope(child: PlantPulseApp()));
}
